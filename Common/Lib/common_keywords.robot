*** Keywords ***
Should contains
    [Documentation]     cho phép kiểm tra list danh sách có tồn tại trong 1 text hay không
    ...    ex:    CHECK    abcghdk jjfdfl    a    c    b    f    f4    56
    [Arguments]      ${text_input}     @{varargs}
    ${text_input}    convert to string     ${text_input}
    FOR    ${i}    IN   @{varargs}
        ${i}    convert to string    ${i}
        should contain     ${text_input}     ${i}
    END

Should not contains
    [Documentation]     cho phép kiểm tra list danh sách có tồn tại trong 1 text hay không
    ...    ex:    CHECK    abcghdk jjfdfl    a    c    b    f    f4    56
    [Arguments]      ${text_input}     @{varargs}
    ${text_input}    convert to string     ${text_input}
    FOR    ${i}    IN   @{varargs}
        should not contain    ${text_input}     ${i}
    END

Log skip test condition
    ${skip}   ${value}    run keyword and ignore error     should be equal   '${TEST STATUS}'    'FAIL'
    ${is_important}       run keyword and return status    should contain    ${TEST TAGS}        important
    run keyword if    '${is_important}'=='True'     set suite variable     ${skip}    ${skip}

Check test run condition
    ${status}   ${value}    Run Keyword And Ignore Error    variable should exist   ${skip}
    run keyword if    '${status}'=='FAIL'                   set suite variable      ${skip}         FAIL
    ${is_important}    run keyword and return status        should contain          ${TEST TAGS}    important
    run keyword if    '${is_important}'=='True'             set suite variable      ${skip}         FAIL
    run keyword if    '${skip}'=='PASS'    fail   SKIP TEST