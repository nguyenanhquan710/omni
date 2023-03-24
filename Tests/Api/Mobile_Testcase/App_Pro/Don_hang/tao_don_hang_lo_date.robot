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
Test Setup          Set bearer token cho testcase mobile

*** Variables ***
${product_code_fbpos}       AutoFBPosProductLodate
${product_code_lodate_mobile}   AutoMobileProductLodate
${page_fb_1}                Thời trang công sở
${ten_lo}                   ABC
${so_luong_ban}             1

*** Test Cases ***
[Mobile - Pro] Tạo đơn với hàng lô date
    [Tags]      KOL-19418    system   api-mobile    pro    dev        facebook
#    Kiểm tra hàng hóa lodate KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}        ${ten_lo}
    Kiểm tra hàng hóa lodate KV đã được tạo      ${product_code_lodate_mobile}    ${product_code_lodate_mobile}        ${ten_lo}
#    Thêm mới KH trên facebook pos        ${page_fb_1}

*** Keywords ***
Set bearer token cho testcase mobile
    ${bearertoken}    ${resp.cookies}    get bearertoken from api      admin
    set test variable      ${bearertoken}     ${bearertoken}
    set test variable      ${resp.cookies}     ${resp.cookies}

Thêm mới KH trên facebook pos
    [Arguments]    ${page_fb_1}
    ${id_kh}       Thêm mới thông tin khách hàng trên facebook pos     ${page_fb_1}
    Set test variable     ${id_kh}    ${id_kh}