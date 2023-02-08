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