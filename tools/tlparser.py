import argparse
import sys
import re
import os

def capfirst(s):
    return s[:1].upper() + s[1:]

def lowfirst(s):
    return s[:1].lower() + s[1:]

def parse_tl(tl):
    definitions = []

    lines = tl.strip().split('\n')
    for line in lines:
        line = line.strip()
        if line and not line.startswith('//'):  # Ignore empty lines and comments
            definitions.append(parse_definition(line))

    return definitions

def parse_definition(line):
    match = re.match(r'(\w+)\s*(.*)\s*=\s*(\w+);', line)
    if not match:
        return None
    name = match.group(1)
    fields = match.group(2).split()
    class_name = match.group(3)
    return {'name': name, 'fields': fields, 'class_name': class_name}

def generate_cpp_class_or_method(definition):
    name = convert_to_camel_case(definition['name'])
    class_name_with_prefix = f"QTd{name}"
    ancestor_class_name = f"QTd{generate_ancestor_class_name(name, definition['class_name'])}"
    cpp_fields = []
    init_params = ['QObject *parent']
    init_body = []
    cpp_params = []
    property_declarations = []
    getter_setter_functions = []
    getter_setter_headers = []
    marshal_json_declarations = []
    unmarshal_json_declarations = []

    breakindent = '\n'
    for field in definition['fields']:
        field_name, field_type = field.split(':')
        cpp_field_name = convert_fieldname(field_name)
        cpp_type = tl_type_to_cpp_type(field_type)
        marshal_json_declarations.append(f'        {{ "{field_name}", m_{cpp_field_name} }}')
        json_unmarshal_type = tl_type_to_json_unmarshal_type(cpp_field_name, cpp_type, field_name, field_type)
        unmarshal_json_declarations.append(json_unmarshal_type)
        cpp_fields.append(f'    {cpp_type} m_{cpp_field_name};')
        init_params.append(f'{cpp_type} {cpp_field_name}_')
        init_body.append(f'        m_{cpp_field_name}({cpp_field_name}_)')
        cpp_params.append(f'{cpp_type} {cpp_field_name}')
        property_declarations.append(f'    Q_PROPERTY({cpp_type} {cpp_field_name} READ {cpp_field_name} WRITE set{capfirst(cpp_field_name)} NOTIFY dataChanged)')
        getter_setter_functions.append(f'{cpp_type} {class_name_with_prefix}::{cpp_field_name}() const {{\n    return m_{cpp_field_name};\n}}\n\nvoid {class_name_with_prefix}::set{capfirst(cpp_field_name)}({cpp_type} value) {{\n    if (m_{cpp_field_name} != value) {{\n        m_{cpp_field_name} = value;\n        emit dataChanged();\n    }}\n}}\n')
        getter_setter_headers.append(f'    {cpp_type} {cpp_field_name}() const;\n    void set{capfirst(cpp_field_name)}({cpp_type} value);')
    cpp_fields_str = breakindent.join(cpp_fields)
    init_params_str = ', '.join(init_params)
    init_body_str = ',\n'.join(init_body)
    property_declarations_str = breakindent.join(property_declarations)
    getter_setter_functions_str = breakindent.join(getter_setter_functions)
    getter_setter_headers_str = breakindent.join(getter_setter_headers)
    marshal_json_declarations_str = ',\n'.join(marshal_json_declarations)
    unmarshal_json_declarations_str = '\n'.join(unmarshal_json_declarations)

    cpp_class_h = f"""#ifndef {class_name_with_prefix.upper()}_H
#define {class_name_with_prefix.upper()}_H

#include <QObject>
#include <QList>
#include "common/qabstracttdobject.h"

class {class_name_with_prefix} : public {ancestor_class_name} {{
    Q_OBJECT
{property_declarations_str}

public:
    explicit {class_name_with_prefix}(QObject *parent = nullptr);
    explicit {class_name_with_prefix}({init_params_str});

{getter_setter_headers_str}

    void unmarshalJson(const QJsonObject &json) override;
    QJsonObject marshalJson() override;

private:
    Q_DISABLE_COPY({class_name_with_prefix})
{cpp_fields_str}

signals:
    void dataChanged();

}};

#endif // {class_name_with_prefix.upper()}_H
"""

    cpp_class_cpp = f"""#include "{class_name_with_prefix.lower()}.h"

#include <QJsonObject>
#include <QJsonArray>

{class_name_with_prefix}::{class_name_with_prefix}(QObject *parent)
    : {ancestor_class_name}(parent)
{{
}}

{class_name_with_prefix}::{class_name_with_prefix}({init_params_str})
    : {init_body_str} {{
}}

{getter_setter_functions_str}
QJsonObject {class_name_with_prefix}::marshalJson() {{
    return QJsonObject{{
        {{ "@type", QTdObject::typeString() }},
{marshal_json_declarations_str}
    }};
}}

void {class_name_with_prefix}::unmarshalJson(const QJsonObject &json) {{
    QJsonObject jsonObj;
    QJsonArray jsonArray;

    {ancestor_class_name}::unmarshalJson(json);
{unmarshal_json_declarations_str}

    emit dataChanged();
}}
"""

    return cpp_class_h, cpp_class_cpp, class_name_with_prefix

def tl_type_to_json_unmarshal_type(cpp_field_name, cpp_type, field_name, tl_field_type):

    if tl_field_type.startswith('vector<') and tl_field_type.endswith('>'):
        inner_type = tl_type_to_unmarshal_type(tl_field_type[7:-1])
        return f'    jsonArray = json["{field_name}"].toArray();\n    for (const QJsonValue &jsonValue : jsonArray) {{\n        m_{cpp_field_name} << jsonValue.{inner_type};\n    }}'

    unmarshal_cpp_type = tl_type_to_unmarshal_type(tl_field_type)
    match tl_field_type:
        case 'double', 'int', 'int32', 'int53', 'int64', 'string', 'Bool':
            return f'    m_{cpp_field_name} = json["{field_name}"].{unmarshal_cpp_type};'
        case 'int':
            return f'    m_{cpp_field_name} = qint16(json["{field_name}"].toInt());'
        case 'int32':
            return f'    m_{cpp_field_name} = qint32(json["{field_name}"].toInt());'
        case 'int53', 'int64':
            return f'    m_{cpp_field_name} = json["{field_name}"].toVariant().toLongLong();'
        case 'string':
            return f'    m_{cpp_field_name} = json["{field_name}"].toString();'
        case 'Bool':
            return f'    m_{cpp_field_name} = json["{field_name}"].toBool();'
        case _:
            return f'    auto newValue = new {cpp_type[:-1]}(this);\n    jsonObj = json["{field_name}"].toObject();\n    newValue.unmarshalJson(jsonObj);\n    m_{cpp_field_name}.reset(newValue);'
        
def check_for_ancestor(definition, ancestor_classes):
    if definition['name'].lower() == definition['class_name'].lower():
        return
    if definition['class_name'] == 'Ok':
        return
    for ancestor in ancestor_classes:
        if ancestor['name'] == definition['class_name']:
            return
    return {'name': definition['class_name'], 'fields': '', 'class_name': definition['class_name']}

def generate_ancestor_class_name(tl_class_name, tl_ancestor_name):
    if tl_ancestor_name == 'Ok':
        return 'OkRequest'
    if (tl_class_name != tl_ancestor_name):
        return tl_ancestor_name
    return 'Object'

def tl_type_to_unmarshal_type(tl_type):
    return {
        'int': 'toInt()',
        'int32': 'toInt()',
        'int53': '.toVariant().toLongLong()',  # Since C++ doesn't have int53, we map it to int64
        'int64': '.toVariant().toLongLong()',
        'double': 'toDouble()',
        'string': 'toString()',
        'bytes': 'std::vector<unsigned char>',
        'Bool': 'toBool()'
    }.get(tl_type, f'ERROR-unknown-type')

def tl_type_to_cpp_type(tl_type):
    if tl_type.startswith('vector<') and tl_type.endswith('>'):
        inner_type = tl_type[7:-1]
        cpp_type = tl_type_to_cpp_type(inner_type)
        return f'QList<{cpp_type}>'
    return {
        'int': 'qint16',
        'int32': 'qint32',
        'int53': 'qint64',  # Since C++ doesn't have int53, we map it to int64
        'int64': 'qint64',
        'double': 'double',
        'string': 'QString',
        'bytes': 'std::vector<unsigned char>',
        'Bool': 'bool',
    }.get(tl_type, f'QTd{convert_to_camel_case(tl_type)}*')

def convert_fieldname(name):
    components = name.split('_')
    result = ''.join(x.capitalize() for x in components)
    return lowfirst(result)

def convert_to_camel_case(name):
    components = name.split('_')
    if len(components) == 1:
        return capfirst(name)
    result = ''.join(x.capitalize() for x in components)
    return lowfirst(result)

def generate_cpp_code(tl):
    definitions = parse_tl(tl)
    cpp_headers = []
    cpp_implementations = []

    ancestor_classes = []

    for definition in definitions:
        ancestor_class = check_for_ancestor(definition, ancestor_classes)
        if ancestor_class:
            ancestor_classes.append(ancestor_class)
        cpp_header, cpp_implementation, class_name = generate_cpp_class_or_method(definition)
        cpp_headers.append((class_name, cpp_header))
        cpp_implementations.append((class_name, cpp_implementation))

    for ancestor_class in ancestor_classes:
        cpp_header, cpp_implementation, class_name = generate_cpp_class_or_method(ancestor_class)
        cpp_headers.append((class_name, cpp_header))
        cpp_implementations.append((class_name, cpp_implementation))


    return cpp_headers, cpp_implementations

def save_to_files(cpp_headers, cpp_implementations):
    for class_name, cpp_content in cpp_headers:
        header_filename = f'{class_name.lower()}.h'
        with open(header_filename, 'w') as f:
            f.write(cpp_content)
        print(f'Saved {header_filename}')

    for class_name, cpp_content in cpp_implementations:
        implementation_filename = f'{class_name.lower()}.cpp'
        with open(implementation_filename, 'w') as f:
            f.write(cpp_content)
        print(f'Saved {implementation_filename}')

def main():
    parser = argparse.ArgumentParser(description='Generate C++ classes from TL definitions')
    parser.add_argument('file', nargs='?', type=argparse.FileType('r'), default=sys.stdin,
                        help='Input file or stdin if not specified')

    args = parser.parse_args()
    tl_description = args.file.read()

    cpp_headers, cpp_implementations = generate_cpp_code(tl_description)
    save_to_files(cpp_headers, cpp_implementations)

if __name__ == "__main__":
    main()