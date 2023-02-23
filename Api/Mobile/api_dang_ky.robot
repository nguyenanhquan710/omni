*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
*** Variables ***
${endpoint_register}        /api/v1/kiotviet/register-merchant

*** Keywords ***
API đăng ký
    [Arguments]    ${ten_gian_hang}=no      ${sdt_dang_ky}=no      ${mat_khau}=no
    ${response}    Lấy access token của API đăng ký
    ${bearer_token}     get value from json    ${response.json()}    $..token
    ${bearer_token}     set variable    ${bearer_token}[0]
    ${name}     generate random string      10      abcdefghik
    ${ten_shop}     set variable if    '${ten_gian_hang}'=='no'     ${name}         ${ten_gian_hang}
    ${sdt_random}       generate random string    7     [NUMBERS]
    ${sdt_random}       catenate    090${sdt_random}
    ${sdt}      set variable if     '${sdt_dang_ky}'=='no'      ${sdt_random}       ${sdt_dang_ky}
    ${pass}     generate random string      6      abcdefghik
    ${password}     set variable if    '${mat_khau}'=='no'      ${pass}     ${mat_khau}
    ${body}    set variable    { "device": "Mobile", "industry": "10", "merchant": "${ten_shop}", "mode_authentication": "otp", "name": "${ten_shop}", "password": "${password}", "phone": "${sdt}", "username": "${sdt}" }
    ${headers}    Create Dictionary    Content-Type=application/json    Authorization=Bearer ${bearer_token}
    Create Session    session1    ${URL_register}    headers=${headers}
    ${response}    post request    session1    ${endpoint_register}    data=${body}
    log    ${response.text}
    log    ${response.json()}
    Log    ${response.cookies}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Lấy access token của API đăng ký
    ${body}    set variable    { "email" : "kiotonline@kiotviet.com", "password" : "22b4f943" }
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    session1    ${URL_register}    headers=${headers}
    ${response}    post request    session1    /api/auth    data=${body}
    log    ${response.text}
    log    ${response.json()}
    Log    ${response.cookies}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}