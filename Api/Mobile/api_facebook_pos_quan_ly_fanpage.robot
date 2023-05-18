*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Resource          ../api_access.robot
*** Variables ***
*** Keywords ***
Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại
    [Arguments]     ${page_id}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearertoken}     Accept=application/json
    Create Session    session1    ${fb_pos_api_endpoint}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1    /api/staff/list?pageId=${page_id}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Thêm kết nối shop theo fanpage id
    [Documentation]    Mỗi lần cần kết nối lại fb cần đổi lại access token facebook trong config
    [Arguments]     ${page_id}    ${page_name}    ${retailerid}=${RETAILER_ID}    ${access_token}=${fb_extended_token}
    ${data}    set variable    [{"access_token":"${access_token}","PageInfo":{"id":"${page_id}","link":"https://www.facebook.com/${page_id}","name":"${page_name}"},"pageid":"${page_id}","retailerid":${retailerid}}]
    log     ${data}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearertoken}     Accept=application/json    Content-Type=application/json
    Create Session    session1    ${fb_pos_api_endpoint}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Post request    session1    /installapp?pageid=${page_id}&retailerid=${retailerid}    data=${data}
    log    ${response.text}
    should contain    ${response.text}     "status":"success"
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Xóa tất cả các kết nối Facebook Fanpage
    ${resp}    Lấy thông tin kết nối Facebook Fanpage
    ${id_list}    get value from json      ${resp.json()}    $..PageInfo.id
    ${fanp_id}    set variable if    ${id_list}     ${id_list}[0]     0
    run keyword if     '${fanp_id}'!='0'    Xóa Nhiều Kết Nối Facebook Fanpage    @{id_list}
    ##check lại
    ${resp}    Lấy thông tin kết nối Facebook Fanpage
    ${id_list}    get value from json      ${resp.json()}    $..PageInfo.id
    ${fanp_id}    set variable if    ${id_list}     ${id_list}[0]     0
    should be equal as strings      ${fanp_id}    0

Xóa nhiều kết nối Facebook Fanpage
    [Arguments]    @{list_id}
    FOR    ${i}    IN    @{list_id}
        Xóa kết nối Facebook Fanpage bằng Fanpage Id    ${i}
    END

Lấy thông tin shopId theo tên Fanpage
    [Arguments]     ${fanpage_name}
    ${resp}    Lấy thông tin kết nối Facebook Fanpage
    ${id_list}    get regexp matches      ${resp}    "link":"https:..www.facebook.com.(\\d+)","name":"${fanpage_name}     1
    ${fanp_id}    set variable if    ${id_list}     ${id_list}[0]     0
    run keyword if     '${fanp_id}'=='0'    Fail     ${fanpage_name}    chưa được kết nối
    [Return]     0

Xóa kết nối Facebook Fanpage bằng Fanpage Id
    [Arguments]    ${page_id}    ${retailerid}=${RETAILER_ID}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearertoken}     Accept=application/json
    Create Session    session1    ${fb_pos_api_endpoint}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Delete request    session1    /uninstallapp?pageid=${page_id}&retailerid=${retailerid}    #data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Lấy thông tin kết nối Facebook Fanpage
    [Documentation]    Key này chỉ lấy được tất cả những page đã được thêm kết nối, còn kết nối fb để lấy id page thì không được vì lỗi accesstoken
    [Arguments]    ${retailerid}=${RETAILER_ID}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearertoken}     Accept=application/json
    Create Session    session1    ${fb_pos_api_endpoint}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1    /webhook_management/list?retailerid=${retailerid}    #data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Lấy thông tin các Facebook Fanpage của tài khoản facebook
    [Documentation]    api này get ra thông tin các page DO TÀI KHOẢN FACEBOOK LÀM ADMIN, bao gồm page id, tên page, access_token...
    [Arguments]    ${access_token_user_fb}
    ${headers}    Create Dictionary    Accept=*/*   Content-Type=application/json; charset=utf-8
    Create Session    session1    ${endpoint_messenger_fb}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1    /v15.0/me/accounts?access_token=${access_token_user_fb}&fields=id%2Cname%2Clink%2Caccess_token%2Cis_published%2Cpicture%7Burl%7D%2Ctasks%2Chas_transitioned_to_new_page_experience&limit=1000&method=get&pretty=0&sdk=joey&suppress_http_code=1
    log    ${response.text}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Lấy thông tin các fanpage Facbook chưa kết nối
    [Arguments]    ${access_token_user_fb}
    ${path}     set variable     /v15.0/me/accounts?access_token=${access_token_user_fb}&fields=id%2Cname%2Clink%2Caccess_token%2Cis_published%2Cpicture%7Burl%7D%2Ctasks%2Chas_transitioned_to_new_page_experience&limit=1000&method=get&pretty=0&sdk=joey&suppress_http_code=1
    ${headers}    Create Dictionary    Accept=*/*   Content-Type=application/json; charset=utf-8
    Create Session    session1    ${endpoint_messenger_fb}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1    ${path}
    log    ${response.text}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Lấy page id theo tên page
    [Arguments]    ${access_token_user_fb}      ${ten_page}
    ${response}    Lấy thông tin các Facebook Fanpage của tài khoản facebook    ${access_token_user_fb}
    ${page_id}    Get data from response json    ${response.json()}     $[data][?(@.name=='${ten_page}')].id
    log to console    page id ${ten_page} là ${page_id}
    run keyword if    '${page_id}' == '0'    FAIL     Không tìm thấy page ID
    [Return]    ${page_id}