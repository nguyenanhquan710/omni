*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
*** Variables ***
${bearer_token}             eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJfaWQiOiI2MjJhZDgzODgyOWQ0MDYyM2Y1MDJmZjIiLCJuYW1lIjoiS2lvdE9ubGluZSIsImVtYWlsIjoia2lvdG9ubGluZUBraW90dmlldC5jb20iLCJ1cGRhdGVkX2F0IjoiMjAyMi0wMy0xMVQwNTowMzo1Mi4yNjIwMDBaIiwiY3JlYXRlZF9hdCI6IjIwMjItMDMtMTFUMDU6MDM6NTIuMjYyMDAwWiIsImV4cCI6MTY2OTYxMTUyNX0.A9KkmrXp902eZejlsxe0m6Wbt-nqphZrGYEPODXDvEk
${URL_register}             https://internal-api.citigo.com.vn/api/
${endpoint_register}        v1/kiotviet/register-merchant

*** Keywords ***
API đăng ký
    [Arguments]    ${ten_gian_hang}=no      ${sdt_dang_ky}=no      ${mat_khau}=no
    ${name}     generate random string      10      abcdefghik
    ${ten_shop}     set variable if    '${ten_gian_hang}'=='no'     ${name}         ${ten_gian_hang}
    ${sdt_random}       generate random string    7     [NUMBERS]
    ${sdt_random}       catenate    090${sdt_random}
    ${sdt}      set variable if     '${sdt_dang_ky}'=='no'      ${sdt_random}       ${sdt_dang_ky}
    ${pass}     generate random string      6      abcdefghik
    ${password}     set variable if    '${mat_khau}'=='no'      ${pass}     ${mat_khau}
    ${body}    set variable    { "device": "Mobile", "industry": "10", "merchant": "${ten_shop}", "mode_authentication": "otp", "name": "${ten_shop}", "password": "${password}", "phone": "${sdt}", "username": "${sdt}" }
    ${headers}    Create Dictionary    Content-Type=application/json    Authorization=${bearer_token}
    Create Session    session1    ${URL_register}    headers=${headers}
    ${response}    post request    session1    ${endpoint_register}    data=${body}
    log    ${response.json()}
    Log    ${response.cookies}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}