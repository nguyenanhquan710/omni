*** Settings ***
Resource                ../../../../../Api/Facebook/api_chuong_trinh_khuyen_mai.robot
Resource                ../../../../../Api/import.robot
Resource                ../../../../../Common/Lib/common_keywords.robot
Resource                ../../../../../Api/Mobile_Pro/hoa_don_khuyen_mai.robot

*** Variables ***
*** Keywords ***

Tạo đơn hàng mua trên 100000 VNĐ giảm giá 5000 VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code}
    ${resp}    Tạo hóa đơn với CTKM giảm giá hóa đơn theo VNĐ          ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code}
    set test variable        ${ma_hoa_don}      ${resp.josn()['Code']}

Kiểm tra đơn hàng trong DS hóa đơn
    [Arguments]    ${ma_hoa_don}
    ${resp}    Lấy danh sách hóa đơn trong DS đơn hàng
    should contain     ${resp.text }    ${ma_hoa_don}
    [Return]    ${resp}

Kiểm tra chi tiết hóa đơn vừa tạo
    [Arguments]    ${ma_hoa_don}    @{check_msg}
    wait until keyword succeeds      2x     ${retry_interval}     Kiểm tra đơn hàng trong DS hóa đơn     ${ma_hoa_don}
    ${check}    Lấy chi tiết hóa đơn     ${ma_hoa_don}
    should contains    ${check.text}    @{check_msg}

Login qua API
    Get BearerToken as suite variable    admin

Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo
    [Arguments]     ${campaign_name}      ${campaign_code}     ${han_muc_tien}     ${gia_giam_vnd}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại mobile giảm giá hóa đơn theo VNĐ        ${campaign_name}    ${han_muc_tien}     ${gia_giam_vnd}     ${campaign_code}

Kiểm tra chương trình khuyến mại giảm giá % đã được tạo
    [Arguments]     ${campaign_name}      ${campaign_code}     ${han_muc_tien}     ${gia_giam_vnd}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại mobile giảm giá hóa đơn theo %        ${campaign_name}    ${han_muc_tien}     ${gia_giam_vnd}     ${campaign_code}