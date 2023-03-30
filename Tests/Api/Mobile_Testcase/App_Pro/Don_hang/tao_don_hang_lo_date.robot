*** Settings ***
Library         ../../../../../Common/Lib/authorize.py
Resource        ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        ../../../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource        ../../../../../Common/Lib/common_keywords.robot
Resource        ../../../../../Api/api_access.robot
Resource        ../../../../../Common/Prepare/Hang_hoa/Sources/thietlap.robot
Resource        ../../../../../Api/api_cpanel_dev_qlkv.robot
Resource        ../../../../../Api/Mobile/api_dang_nhap.robot
Resource        ../../../../../Api/Pos_Online/api_facebook_pos.robot
Resource        ../../../../../Api/api_don_hang_facebook_pos.robot
Test Setup          Set bearer token cho testcase mobile

*** Variables ***
${product_code_fbpos}       AutoFBPosProductLodate
${ten_lo}                   ABC
*** Test Cases ***
[Mobile - Pro] Tạo đơn với hàng lô date
    [Tags]      KOL-19418    system   api-mobile    pro    dev        facebook
    Kiểm tra hàng hóa lodate KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}        ${ten_lo}
    Tạo đơn hàng lodate nhiều dòng      ${product_code_fbpos}

*** Keywords ***
Set bearer token cho testcase mobile
    ${bearertoken}    ${resp.cookies}    get bearertoken from api      admin
    set test variable      ${bearertoken}     ${bearertoken}
    set test variable      ${resp.cookies}     ${resp.cookies}