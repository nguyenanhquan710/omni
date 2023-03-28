*** Settings ***
Resource          ../api_access.robot
Resource          ../api_shopee.robot
Resource          api_pos.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py

*** Variables ***
${endpoint_shopee_webhook_tool}                     ${endpoint_webhook_tool}
*** Keywords ***
Click đọc thông báo
    [Arguments]    ${id_thong_bao}
    ${path}    set variable     /kol-noti/notification/make-read/${id_thong_bao}
    # GET req
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${endpoint_notifiation}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post request     lolo1    ${path}     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Kiểm tra thông báo chưa đọc
    [Arguments]    ${id_thong_bao}     @{check_msg}
    ${res}    Lấy chi tiết thông báo    ${id_thong_bao}
    should contains    ${res}     @{check_msg}

Kiểm tra thông báo đã đọc
    [Arguments]    ${id_thong_bao}     @{check_msg}
    ${res}    Lấy chi tiết thông báo    ${id_thong_bao}
    should contains    ${res}     @{check_msg}

Lấy chi tiết thông báo
    [Arguments]    ${id_thong_bao}
    ${resp}    Lấy danh sách thông báo
    ${data}    get value from json     ${resp.json()}    $..data[?(@._id=='${id_thong_bao}')]
    ${data}    set variable     ${data}[0]
    Log     ${data}
    [Return]      ${data}

Lấy ID thông báo theo mã Return Id
    [Arguments]     ${return_id}
    ${resp}    Lấy danh sách thông báo
    ${return_id}     convert to string    ${return_id}
    ${id_list}    get value from json     ${resp.json()}    $..data[*]._id
    FOR    ${i}    IN     @{id_list}
        ${check_msg}    Get Value From Json      ${resp.json()}     $..data[?(@._id=="${i}")]
        ${check_msg}     convert to string    ${check_msg}[0]
        ${check}    run keyword and return status    should contain    ${check_msg}    ${return_id}
        ${id}      set variable if     '${check}'=='True'       ${i}
        exit for loop if     ${check}
        run keyword if    '${i}'=='${id_list}[-1]'    Fail     Không có Id thông báo nào chứa  ${return_id}
    END
    [Return]     ${id}

Lấy danh sách thông báo
    [Arguments]    ${page}=1    ${limit}=25
    ${path}    set variable     /kol-noti/notification/list?page=${page}&limit=${limit}
    # GET req
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${endpoint_notifiation}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get request     lolo1    ${path}     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}