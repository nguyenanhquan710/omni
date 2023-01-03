*** Settings ***
Resource        ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        ../../../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource        ../../../../../Common/Lib/common_keywords.robot
Resource        ../../../../../Api/api_access.robot
Resource        ../../../../../Api/api_cpanel_dev_qlkv.robot
*** Variables ***
*** Keywords ***
Kiểm tra thông tin kết nối tại Connect Facbokk Fanpage
    [Arguments]    @{check_msg}
    ${resp}     Lấy Thông Tin Kết Nối Facebook Fanpage
    should contains    ${resp.text}     @{check_msg}

Set bearer token cho testcase mobile
    ${bearertoken}    ${resp.cookies}    get bearertoken from api      admin
    set suite variable      ${bearertoken}     ${bearertoken}