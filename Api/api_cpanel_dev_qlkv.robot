*** Settings ***
Library             JSONLibrary
Library             RequestsLibrary
Library             String
Library             StringFormat
Library             BuiltIn

*** Variables ***
${endpoint_cpanel_dev}              https://cpanel-dev.kiotonline.shop
${cookie}                           ss-tok=eyJhbGciOiJSU0EtT0FFUCIsImVuYyI6IkExMjhDQkMtSFMyNTYiLCJraWQiOiJzQngifQ.EZBQilEwHbCQOeoU-FsO7jRR_na8qwF0zoB_Vejic-OashbNT3gUHZHLJ_YrqpK7gfnVUxYvLfFmYmD3_XzO0bI8VLb9SjSQhLoNUifNwHbjTG8j_RP7KzMvWx1jcYjhM2qmANYqHpjIQQg5rgnjlZ8N_IWJKmfpQBJ2JIsoYHwBJCeKv7JkoXW0upK7Tr3lh8oK-H5s7iS222-KEV39i26BGruCqbscSKrMA-6GQBrtHf9ftsisk7kgFlHoP74p_kGiby618nG50GG3w6Bb04-d4H5YzeI6lWdFaux73AsLuLi1R2NFrTSUaoZRrE-UpdpxtJA_1Z-26ZseCjVoPg.0ejQmgY8cjhN-ZZShrycLw.dsCJBRE1fV2s6cnuV3sETP5blEFALeA9dAPh46hMBxs1qwYsvSeG1vSUvg3xl5TgxQsSLdkEQksdKlJnx8oY45uYgx2qkHwFpD5QySHKqoFP3SPS6bVN6WrVEBUsUP6LpGwHUSJplFoejdVufOC8nAfEbRYi7Mfn7AVuPgsjyASBCCFxTuoljC-pDNtwYvmR5BHP8FedTazzkDQBEAKk38YZUibky2XzjhJfm1mh_jESFSC6EVvMqfnhT8Ns-4mWTRjl21EPBbyTqy3ahgWkBVCua5rVnRZykddmmV-ogW8LXQa7sCCGRq6YD73yIm1ego5aJpHUtjKwBifWJCluO05nXkepu-Tdxe-0DhTt2GG_vXBNE7hMfWur0mnwEDciIZaW2o-mi5MXFf4fP8VqbCqM-5W-tvAZvUf2yhG-ZGgtu1EKNsTfZ_Q2ZPpjG8A1sQlgcxTE8uWxMUX0bLJMXmgZdiiKhFd3XS_W9DqlH7o.p0g7vd1LS5aPi-jQfOKhvL7tiUKN7dKEKutP9fPkziM

*** Keywords ***
Lấy Token cpanel dev
    ${headers}    Create Dictionary          InternalApiToken=K1oTv!3T@N0j5     Cookie=${cookie}
    Create Session    session1    ${endpoint_cpanel_dev}        timeout=${timeout}     max_retries=${max_retries}    headers=${headers}     verify=True
    ${response}    Get request    session1    /api/retailers/getToken
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${token}    set variable     ${response.json()['bearerToken']}
    [Return]     ${token}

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