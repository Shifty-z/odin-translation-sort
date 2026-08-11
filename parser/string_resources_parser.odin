package parser

import "../lexer"
import "core:fmt"
import "core:strings"
import "core:sort"
import "core:slice"

// These files should start with <?xml version="1.0" encoding="UTF-8"?>
EXPECTED_MINIMUM_NUMBER_OF_RUNES :: 38
NUMBER_OF_GREATER_THAN_SYMBOLS_IN_XML_EXPRESSION :: 2
XML_TAG_RESOURCE_END_LENGTH :: 11
XML_TAG_RESOURCE_START_LENGTH :: 10
//   Skip the first 14 runes because they're part of the XML itself
//   ( +1 for < + 6 for string + 1 whitespace + 4 for name +2 for ="
//   keep building the property until you hit a quote
XML_TAG_STRING_START_OF_NAMES_QUOTED_VALUE :: 14

ParserError :: enum {
    NONE,
    INPUT_IS_TOO_SHORT,
    NOT_ENOUGH_XML_TAGS,
    DOES_NOT_START_WITH_XML_DECLARATION,
    DOES_NOT_HAVE_XML_TAG_RESOURCE_START,
    DOES_NOT_HAVE_XML_TAG_RESOURCE_END,
    NO_STRING_TAGS
}

ParserType :: enum {
    XML_TAG_DECLARATION,
    COMMENT,
    XML_TAG_RESOURCE_START,
    XML_TAG_RESOURCE_END,
    STRING
}

ParsedToken :: struct {
    type: ParserType,
    value: string,
}

XML_TAG_NAME_DECLARATION :: "XML_Declaration"
XML_TAG_DECLARATION :: `<?xml version="1.0" encoding="UTF-8"?>`
XML_TAG_NAME_RESOURCE_START :: "Resource_Start"
XML_TAG_RESOURCE_START :: "<resources>"
XML_TAG_NAME_RESOURCE_END :: "Resource_End"
XML_TAG_RESOURCE_END :: "</resources>"
XML_TAG_STRING_OPENING_WITH_NAME_AND_NAME_FIRST_QUOTE :: `<string name="`
XML_TAG_STRING_NAMES_DELIMITER :: '\"'

XMLObject :: union {
    []XMLType,
    ParserError,
}

XMLType :: union {
    XMLString,
    XMLGenericObject,
}

XMLString :: struct {
    name: string,
    value: string,
}

// Represents any XML content that is not a <string> tag. Value is the
// raw XML for the XML tag.
XMLGenericObject :: struct {
    value: string,
}

//   Converts individual lexed tokens into a structure holding the accumulated
//   value and its associated ParserType. An "accumulated value" is something
//   like an XML comment, a <string> tag, etc.
//   ParserError: If this is not .NONE, then the returned slice of tokens is NIL.
extract_lines :: proc(tokens: []lexer.Token) -> (ParserError, []ParsedToken) {
    if EXPECTED_MINIMUM_NUMBER_OF_RUNES > len(tokens) {
        fmt.println("ERROR: File did not contain the expected minimum number of runes. This should at least contain the XML declaration line!")
        return ParserError.INPUT_IS_TOO_SHORT, nil
    }

    parsed_tokens := make([dynamic]ParsedToken)

    for token_position := 0; token_position < len(tokens); token_position += 1 {
        token := tokens[token_position]

        if lexer.TokenType.LessThan != token.type {
            continue
        }

        // parse the XML declaration line
        if lexer.TokenType.Question == tokens[token_position + 1].type {
            builder := strings.builder_make()

            index := token_position
            for ; index < len(tokens); index += 1 {
                scanned_token := tokens[index]
                strings.write_rune(&builder, scanned_token.value)

                if lexer.TokenType.GreaterThan == scanned_token.type {
                    break
                }
            }

            // You subtract one and it seemed to fix your test of malformed.xml but broke the normal sample.xml
            // You subtract one from this because the loop increments as well.
            token_position += EXPECTED_MINIMUM_NUMBER_OF_RUNES - 1
            xml_declaration := strings.to_string(builder)
            xml_declaration_token := ParsedToken { type = ParserType.XML_TAG_DECLARATION, value = xml_declaration }
            append(&parsed_tokens, xml_declaration_token)
        }
        else if lexer.TokenType.Exclamation == tokens[token_position + 1].type {
            builder := strings.builder_make()

            index := token_position
            for ; index < len(tokens); index += 1 {
                scanned_token := tokens[index]
                strings.write_rune(&builder, scanned_token.value)

                // Review previous tokens, so you don't have to manually
                // add -- before the > you broke at. This also allows you
                // to avoid having a boolean to see whether you found
                // "--" before you hit ">" and broke
                is_comment_closing_tag :=
                lexer.TokenType.GreaterThan == scanned_token.type &&
                lexer.TokenType.Minus == tokens[index - 1].type &&
                lexer.TokenType.Minus == tokens[index - 2].type

                if is_comment_closing_tag {
                    break
                }
            }

            comment := strings.to_string(builder)
            comment_token := ParsedToken { type = ParserType.COMMENT, value = comment }
            append(&parsed_tokens, comment_token)
            token_position += strings.rune_count(comment) - 1
        }
        else if lexer.TokenType.Letter == tokens[token_position + 1].type &&
        'r' == tokens[token_position + 1].value { // Start of the resource opening tag
            builder := strings.builder_make()

            index := token_position
            for ; index < len(tokens); index += 1 {
                scanned_token := tokens[index]
                strings.write_rune(&builder, scanned_token.value)

                if lexer.TokenType.GreaterThan == scanned_token.type {
                    break
                }
            }

            opening_tag := strings.to_string(builder)
            opening_tag_token := ParsedToken { type = ParserType.XML_TAG_RESOURCE_START, value = opening_tag }
            append(&parsed_tokens, opening_tag_token)
            token_position += XML_TAG_RESOURCE_START_LENGTH - 1
        }
        else if lexer.TokenType.Letter == tokens[token_position + 1].type &&
        's' == tokens[token_position + 1].value { // Start of the string opening tag

            builder := strings.builder_make()
            index := token_position
            greater_than_count := 0

            for ; index < len(tokens); index += 1 {
                scanned_token := tokens[index]
                strings.write_rune(&builder, scanned_token.value)
                was_closing_symbol_found := NUMBER_OF_GREATER_THAN_SYMBOLS_IN_XML_EXPRESSION == greater_than_count

                if lexer.TokenType.GreaterThan == scanned_token.type {
                    greater_than_count += 1
                }

                if was_closing_symbol_found {
                    break
                }
            }

            extracted_string := strings.to_string(builder)
            string_token := ParsedToken { type = ParserType.STRING, value = extracted_string }
            append(&parsed_tokens, string_token)
            token_position += strings.rune_count(extracted_string) - 1
        }
        else if lexer.TokenType.ForwardSlash == tokens[token_position + 1].type &&
        lexer.TokenType.Letter == tokens[token_position + 2].type &&
        'r' == tokens[token_position + 2].value {
            builder := strings.builder_make()
            index := token_position

            for ; index < len(tokens); index += 1 {
                scanned_token := tokens[index]
                strings.write_rune(&builder, scanned_token.value)
                if lexer.TokenType.GreaterThan == scanned_token.type {
                    break
                }
            }
            resources_closing_tag := strings.to_string(builder)
            resources_closing_token := ParsedToken { type = ParserType.XML_TAG_RESOURCE_END, value = resources_closing_tag }
            append(&parsed_tokens, resources_closing_token)
            token_position += XML_TAG_RESOURCE_END_LENGTH - 1
        }
    }

    // Should start with XML Declaration
    if ParserType.XML_TAG_DECLARATION != parsed_tokens[0].type {
        return ParserError.DOES_NOT_START_WITH_XML_DECLARATION, nil
    }

    // There should be at least 3 lines: XML Declaration, <resource> and </resource>
    was_opening_resource_found := false
    was_closing_resource_found := false
    for &token in parsed_tokens {
        if ParserType.XML_TAG_RESOURCE_START == token.type {
            was_opening_resource_found = true
        }

        if ParserType.XML_TAG_RESOURCE_END == token.type {
            was_closing_resource_found = true
        }
    }

    if !was_opening_resource_found {
        return ParserError.DOES_NOT_HAVE_XML_TAG_RESOURCE_START, nil
    }

    if !was_closing_resource_found {
        return ParserError.DOES_NOT_HAVE_XML_TAG_RESOURCE_END, nil
    }

    return ParserError.NONE, parsed_tokens[:]
}

// Expects the caller to clean-up the returned result
parse_string_tags :: proc(xml_lines: []ParsedToken) -> XMLObject {
// Count the number of <string> tags to determine how large the array must be
    string_tags_size := count_number_of_string_tags(xml_lines)
    if 0 == string_tags_size {
        return ParserError.NO_STRING_TAGS
    }

    string_tags := make([dynamic]XMLString, 0, string_tags_size)

    for &xml_token in xml_lines {
        if ParserType.STRING != xml_token.type do continue

        // First: Extract the name
        string_index := XML_TAG_STRING_START_OF_NAMES_QUOTED_VALUE
        builder := strings.builder_make()
        for ; string_index < strings.rune_count(xml_token.value); string_index += 1 {
            letter_in_name := cast(rune)xml_token.value[string_index]

            if XML_TAG_STRING_NAMES_DELIMITER == letter_in_name {
                break
            }
            strings.write_rune(&builder, letter_in_name)
        }

        extracted_name := strings.to_string(builder)

        // Second: Extract the displayable value
        //  string_index should be at the closing quote for the name's value.
        //  string_index +1 is at > and +1 to start at the value
        //  collect all runes, stopping at <. Stop processing at < because
        //  you can create that, if needed.
        builder = strings.builder_make()
        string_index += 2
        for ; string_index < strings.rune_count(xml_token.value); string_index += 1 {
            letter_in_displayable_value := cast(rune)xml_token.value[string_index]

            // You can create the closing tag. You only need to extract the
            // XML String's body content.
            is_current_letter_start_of_xml_closing_tag := letter_in_displayable_value == '<'
            if is_current_letter_start_of_xml_closing_tag {
                break
            }
            strings.write_rune(&builder, letter_in_displayable_value)
        }

        extracted_value := strings.to_string(builder)
        string_tag := XMLString {
            name = extracted_name,
            value = extracted_value
        }
        append(&string_tags, string_tag)
    }

    // You are sorting XML String tags by their identified name this way because
    // it's the easiest way to use the provided standard library procedures to do
    // what you want. There's likely a better way to use the sort_by_cmp proc
    // that you didn't find when trying that approach originally.
    xml_names := make([dynamic]string, 0, len(string_tags))
    for tags in string_tags {
        append(&xml_names, tags.name)
    }
    slice.sort(xml_names[:])

    sorted_string_tags := make([dynamic]XMLType, 0, len(string_tags))
    append(&sorted_string_tags, XMLGenericObject { value = XML_TAG_DECLARATION } )
    append(&sorted_string_tags, XMLGenericObject { value = XML_TAG_RESOURCE_START } )

    for name, index_of_name in xml_names {
        for string_tag in string_tags {
            if name == string_tag.name {
                append(&sorted_string_tags, string_tag)
            }
        }
    }
    append(&sorted_string_tags, XMLGenericObject { value = XML_TAG_RESOURCE_END } )

    return sorted_string_tags[:]
}

@(private)
count_number_of_string_tags :: proc(xml_lines: []ParsedToken) -> int {
    string_tags_size := 0

    for &line in xml_lines {
        if ParserType.STRING == line.type {
            string_tags_size += 1
        }
    }

    return string_tags_size
}


print_template_xml_generic_object :: proc(generic_xml_object: XMLGenericObject) -> string {
    return fmt.tprint(generic_xml_object.value)
}

print_template_xml_string :: proc(xml_string: XMLString, number_of_leading_whitespaces: int) -> string {
    builder := strings.builder_make()
    leading_whitespaces := strings.repeat(" ", number_of_leading_whitespaces)

    strings.write_string ( &builder,  leading_whitespaces)
    strings.write_string ( &builder,  XML_TAG_STRING_OPENING_WITH_NAME_AND_NAME_FIRST_QUOTE)
    strings.write_string ( &builder,  xml_string.name)
    strings.write_string ( &builder,  `">`)
    strings.write_string ( &builder,  xml_string.value)
    strings.write_string ( &builder,  `</string>`)

    return strings.to_string(builder)
}
