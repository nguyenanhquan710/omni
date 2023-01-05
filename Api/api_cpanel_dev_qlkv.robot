*** Settings ***
Library             JSONLibrary
Library             RequestsLibrary
Library             String
Library             StringFormat
Library             BuiltIn

*** Variables ***
${endpoint_cpanel_dev}              https://cpanel-dev.kiotonline.shop
${cookie}                           ss-id=U8hewlZRSZF394ITeqpy; ss-opt=temp; ss-pid=X4BckxUG5mMMQAFo8epj; ss-tok=eyJhbGciOiJSU0EtT0FFUCIsImVuYyI6IkExMjhDQkMtSFMyNTYiLCJraWQiOiJzQngifQ.JKTZ0UA0imIJE6440EOtAZDeSU4ZmtlqnL9a3nIe0IBDRM74Ydhxa1M1ZAZtW-gS-UPpPJ53wcI9nvvAxXJK4MMmAxec-BP_8elwUxYq4Y-eIfE5zaBQLXdglb2EwyKtdvyGHVC04Qm-97ShqJSnxfLCg3OZgSUGOahdOFR3Hnnf2KwtRjAcm6CQUQHLet2btMHhC5qyl1bN3sUkTEzbeNSZmlTwn-XeBTDHnEBvFM7by_tDdVfMSCNbThTK_KVdtf7QCdiOvCOHTL--8oSF_LzDPx628pCHQEuq24KBMUUxCXDxZ-mb38hEuXXld9szn4VLXPl0uQ9EOebyyI8epA.J8wL_EkbbcDJMLrDxX--pA.0nV4CpBCLWT_x1GWJVdsAQqzQGa0CMNhlRhrFFAAhQNYuUbx3weE4-N0r3n3BOCbzDz4PMJiZuuN1iR18kcJlNnqcsXXz_ff_Wd1_k2BBgawEdXUHP04-HCWneeYgdN8fyGRmzudWgh_aQa2JkPckEUEPw8bVX082cbkkm0Z4D5J65Spb5sHhgRHk4QLvd8KAi5-jknb5Mp--kugV15FLK90gehmjOAAMsz2repf_aG0bs8uidvQBKEYdS-ajHAC6e0oSWc--3KHP6vmuPOi6o4PSWFWHUoNIQGrStSZIoLsEPVhM8p-5855lawja7yH5eQO7cJ9Z6WqjnS5ivy3HhN_7W__VLBdNPverFeky6S7ha8l1OlEZUmeC-Fvr5FMmqWRCCDH4Xz0RA4Eg-Ug8QNpfgrT6nWKin3uz1I09IMZaKMli11k3aCiXN7dsioaNU1hisyv_hvF3xKq716gZXGupddzW4tNS5UqQBvOeME.uVoYeFREzHbUUAdTYPF314kP3UNxB5fdTrSlEQgaF-c

*** Keywords ***
Thay đổi tính năng Block Unit trong quản lý fanpage
    [Arguments]    ${so_luong}    ${retailer_id}=${retailer_id}
    ${resp}    Lấy thông tin Feature Management
    ${resp}    Update Value To Json     ${resp.json()}     $[?(@.Name=='Quản lý fanpage')].BlockUnit     ${so_luong}
    ${resp}    convert to string    ${resp}
    ${resp}    replace string     ${resp}    '    "
    log     ${resp}
    ${body}    set variable    	 {"RetailerId":${retailer_id},"Settings":${resp},"RetailerCode":"${retailer}","IsMyKiotExist":false}
    Log    ${body}
    ${retailer_id}    set variable     ${RetailerId}
    ${headers}    Create Dictionary            cookie=${cookie}    content-type=application/json;charset=UTF-8
    Create Session    session1    ${endpoint_cpanel_dev}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Post request    session1    /api/setting/${retailer_id}/feature?retailer_id=${retailer_id}     data=${body}
    log    ${response.text}
    should contain     ${response.text}    Save Success
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Lấy thông tin Feature Management
    [Arguments]    ${retailer_id}=${retailer_id}
    ${retailer_id}    set variable     ${RetailerId}
    ${headers}    Create Dictionary            cookie=${cookie}
    Create Session    session1    ${endpoint_cpanel_dev}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1    /api/setting/${retailer_id}/feature?retailer_id=${retailer_id}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Thay đổi ngày hết hạn gói sàn TMĐT
    [Arguments]       ${expired_date}    ${retailer_id}=${retailer_id}
    ${resp}    Lấy thông tin Feature Management
    ${resp}    Update Value To Json     ${resp.json()}          //input[@id='OmniChannelExpiredDate11']        ${expired_date}
    ${resp}    convert to string    ${resp}
    ${resp}    replace string     ${resp}    '    "
    log     ${resp}
    ${body}    set variable    	 {"RetailerId":${retailer_id},"Settings":${resp},"RetailerCode":"${retailer}","IsMyKiotExist":false}
    Log    ${body}
    ${retailer_id}    set variable     ${RetailerId}
    ${headers}    Create Dictionary            cookie=${cookie}    content-type=application/json;charset=UTF-8
    Create Session    session1    ${endpoint_cpanel_dev}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Post request    session1    /api/setting/${retailer_id}/feature?retailer_id=${retailer_id}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}
