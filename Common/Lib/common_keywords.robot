*** Keywords ***
Should contains
    [Documentation]     cho phép kiểm tra list danh sách có tồn tại trong 1 text hay không
    ...    ex:    CHECK    abcghdk jjfdfl    a    c    b    f    f4    56
    [Arguments]      ${text_input}     @{varargs}
    ${text_input}    convert to string     ${text_input}
    FOR    ${i}    IN   @{varargs}
        should contain     ${text_input}     ${i}
    END