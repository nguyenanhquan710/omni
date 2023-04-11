*** Settings ***
Resource                ../../../../../Api/Facebook/api_chuong_trinh_khuyen_mai.robot
Resource                ../../../../../Api/import.robot
Resource                ../../../../../Common/Lib/common_keywords.robot
Resource                ../../../../../Api/Mobile_Pro/khuyen_mai_don_hang.robot
*** Variables ***
*** Keywords ***
Kiểm tra chương trình khuyến mại mua hàng tặng hàng đã được tạo
    [Arguments]     ${campaign_name}     ${campaign_code}     ${ma_hh_mua}     ${so_luong_hh_mua}     ${ma_hh_tang}     ${so_luong_hh_tang}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại hàng hóa mobile mua hàng tặng hàng     ${campaign_name}     ${ma_hh_mua}     ${so_luong_hh_mua}     ${ma_hh_tang}     ${so_luong_hh_tang}    ${campaign_code}

Tạo đơn hàng có giảm giá đơn hàng VNĐ 1 dòng
    [Arguments]     ${page_id}       ${social_id}     ${ma_hh_mua}     ${so_luong_hh}     ${promotion_code}
    ${resp}    Tạo đơn hàng thường thuộc CTKM giảm giá VNĐ 1 dòng    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo
    [Arguments]     ${campaign_name}      ${campaign_code}     ${han_muc_tien}     ${gia_giam_vnd}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại mobile giảm giá hóa đơn theo VNĐ        ${campaign_name}    ${han_muc_tien}     ${gia_giam_vnd}     ${campaign_code}

Login qua API
    Get BearerToken as suite variable    admin