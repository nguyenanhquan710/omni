*** Settings ***
Library           SeleniumLibrary

*** Keywords ***
Wait until page finish loading
    run keyword and ignore error    wait until page does not contain element    ${loading_pannel}       
    run keyword and ignore error    wait until page contains element            ${loading_pannel}       10s
    run keyword and ignore error    wait until page does not contain element    ${loading_mask}         20s

Wait until table finish loading
    run keyword and ignore error    wait until page contains element            ${loading_mask}
    run keyword and ignore error    wait until page does not contain element    ${loading_mask}

*** Variables ***
${loading_pannel}       //div[@id='LoadingPanel' and @style='display: none;']
${loading_mask}         //div[@class='k-loading-mask']