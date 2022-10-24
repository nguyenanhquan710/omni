*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Api/Pos_Online/api_shopee.robot
Resource           ../../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../../Api/api_shopee.robot
Library            DateTime

*** Variables ***
*** Keywords ***
Hủy kết nối giữa hh sàn và Kv nếu có
    [Arguments]     ${sku_hh_san}
    ${resp}    Lấy thông tin hàng hóa sàn shopee tại KV    ${sku_hh_san}
    ${check}    run keyword and return status     should contain     ${resp.text}    "KvProductSku":""
    run keyword if     '${check}'=='False'    Xóa liên kết hàng hóa pos     ${sku_hh_san}