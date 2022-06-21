*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
*** Variables ***
${Endpoint_mobile}                            https://api-mobileprem.kiotonline.com
*** Keywords ***
Tạo hàng hóa trên app
    [Arguments]