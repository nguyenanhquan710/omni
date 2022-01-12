*** Keywords ***
Should contains
    [Documentation]     cho phép kiểm tra list danh sách có tồn tại trong 1 text hay không
    ...    ex:    CHECK    abcghdk jjfdfl    a    c    b    f    f4    56
    [Arguments]      ${text_input}     @{varargs}
    ${text_input}    convert to string     ${text_input}
    FOR    ${i}    IN   @{varargs}
        should contain     ${text_input}     ${i}
    END

Log skip test condition
    ${skip}   ${value}    Run Keyword And Ignore Error    run keywords
    ...     should contain    ${TEST TAGS}   important
    ...     AND
    ...     should be equal   '${TEST STATUS}'    'FAIL'
    set suite variable     ${skip}    ${skip}

Check test run condition
    ${status}   ${value}    Run Keyword And Ignore Error    variable should exist   ${skip}
    run keyword if    '${status}'=='FAIL'                   set suite variable      ${skip}      FAIL
    run keyword if    '${skip}'=='PASS'    fail   SKIP TEST