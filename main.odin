package main

import "lexer"
import "parser"
import "core:os/os2"
import "core:flags"
import "core:fmt"

Program_Args :: struct {
    input: string `flags:"input" usage:"A string containing XML."`,
    file: string `flags:"file" usage:"A string pointing to an XML file, path included. For example, /Users/YourUser/Documents/SomeFile.xml"`
}

get_program_args :: proc() -> Program_Args {
    args := Program_Args{ }

    // ERROR: encountered while parsing program arguments.
    // Don't try to fix anything, just terminate with an error message.
    parse_err := flags.parse(&args, os2.args[1:])
    if nil != parse_err {
        flags.print_errors(Program_Args, parse_err, "Translation Sorter", .Odin)
        os2.exit(1)
    }

    // ERROR: No input source was provided, so the app should terminate.
    was_filename_provided := "" != args.file
    was_input_string_provided := "" != args.input
    if !was_filename_provided && !was_input_string_provided {
        fmt.printfln("%s - You must provide some input" +
        " source. Try again with `-input` or `-file`", #procedure)
        os2.exit(1)
    }

    if was_filename_provided {
        data, err := os2.read_entire_file(args.file,
        context.temp_allocator)

        if nil != err {
            fmt.printfln("%s - Unable to read the file" +
            " provided by `args.file`", #procedure)
            os2.exit(1)
        }
        args.input = cast(string) data
    }

    return args
}

main :: proc() {
    program_args := get_program_args()

    lexed_tokens := lexer.lex(program_args.input)
    defer delete(lexed_tokens)

    parse_error, xml_lines := parser.extract_lines(lexed_tokens)
    defer delete(xml_lines)

    if parser.ParserError.NONE != parse_error {
        fmt.printfln("ERROR: Problem extracting lines during the parsing phase. Error: %v", parse_error)
        return
    }

    switch xml_object in parser.parse_string_tags(xml_lines) {
    case parser.ParserError: fmt.printfln("ERROR - parse_string_tags returned with a parser error: %v", xml_object)
    case []parser.XMLType:
        defer delete(xml_object)

        for value in xml_object {
            switch xml_object in value {
            case parser.XMLString: fmt.println(parser.print_template_xml_string(xml_string = xml_object, number_of_leading_whitespaces = 4))
            case parser.XMLGenericObject: fmt.println(parser.print_template_xml_generic_object(generic_xml_object = xml_object))
            }
        }
    }
}

