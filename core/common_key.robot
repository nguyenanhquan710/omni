*** Settings ***
Library         Selenium2Library
Library         String
*** Variables ***
*** Keywords ***
wait until element is enabled and click element
    [Arguments]    ${XPATH}
    sleep    1s
    run keywords    wait until element is enabled    ${XPATH}    timeout=1m   AND    sleep    1s    AND    click element    ${XPATH}

wait until element is enabled and input text
    [Arguments]    ${XPATH}    ${text}
    sleep    1s
    run keywords    wait until element is enabled    ${XPATH}    timeout=40s    AND    sleep    1s    AND   input text     ${XPATH}    ${text}

add var to path
    [Arguments]    ${XPATH}
    replace string using regexp