*** Settings ***
Resource                ../../../../../Api/Facebook/api_chuong_trinh_khuyen_mai.robot
Resource                ../../../../../Api/import.robot
Resource                ../../../../../Common/Lib/common_keywords.robot
Resource                ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
*** Variables ***
*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin

Kiểm tra chương trình khuyến mại đã được tạo
    [Arguments]     ${campaign_name}      ${campaign_code}     ${han_muc_tien}     ${gia_giam_vnd}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should contain     ${resp.text}     ${campaign_code}
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại mobile giảm giá hóa đơn theo VNĐ        ${campaign_name}    ${han_muc_tien}     ${gia_giam_vnd}     ${campaign_code}