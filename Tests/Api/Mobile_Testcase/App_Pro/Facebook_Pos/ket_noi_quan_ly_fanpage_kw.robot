*** Settings ***
Resource        ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        ../../../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource        ../../../../../Common/Lib/common_keywords.robot
Resource        ../../../../../Api/api_access.robot
Resource        ../../../../../Api/api_cpanel_dev_qlkv.robot
*** Variables ***
*** Keywords ***
Thêm nhiều kết nối Fanpage Facebook
    [Arguments]    ${fanpage_id_list}    ${fanpage_name_list}    ${access_token_list}
    ${lenght}    get length     ${fanpage_id_list}
    ${log}    create list
    FOR    ${i}    IN RANGE    ${lenght}
        ${resp}    ${x1}    run keyword and ignore error     Thêm kết nối shop theo fanpage id    ${fanpage_id_list}[${i}]     ${fanpage_name_list}[${i}]     access_token=${access_token_list}[${i}]
#        sleep    10s
        append to list    ${log}      ${resp}
        append to list    ${log}      ${x1}
    END
    log    ${log}

Kiểm tra thông tin kết nối tại Connect Facebook Fanpage
    [Arguments]    @{check_msg}
    ${resp}     Lấy Thông Tin Kết Nối Facebook Fanpage
    should contains    ${resp.text}     @{check_msg}

Set bearer token cho testcase mobile
    ${bearertoken}    ${resp.cookies}    get bearertoken from api      admin
    set suite variable      ${bearertoken}     ${bearertoken}