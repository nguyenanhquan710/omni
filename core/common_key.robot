*** Settings ***
Library         Selenium2Library
*** Variables ***
*** Keywords ***
wait until element is enabled and click element
    [Arguments]    ${XPATH}
    sleep    2s
    run keywords    wait until element is enabled    ${XPATH}    timeout=1m   AND    sleep    2s    AND    click element    ${XPATH}

wait until element is enabled and input text
    [Arguments]    ${XPATH}    ${text}
    sleep    2s
    run keywords    wait until element is enabled    ${XPATH}    timeout=40s    AND    sleep    1s    AND   input text     ${XPATH}    ${text}
