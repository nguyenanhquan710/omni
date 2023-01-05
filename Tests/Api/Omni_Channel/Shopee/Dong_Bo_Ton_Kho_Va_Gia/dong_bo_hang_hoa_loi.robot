*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API

*** Variables ***
${ma_sp_kv}                 AUTOhanghoadongboloi
${sp_shopee_1}              AUTOPriceSync1

*** Test Cases ***
[Shopee] Hàng hóa đồng bộ thành công mất khỏi danh sách đồng bộ lỗi
    [Documentation]     Hàng hóa có giá =0 khi đồng bộ giá hàng hóa thì Hàng hóa hiển thị trong DS đơn lỗi
    ...     Cập nhật giá hàng hóa = 10000
    ...     Expect : Hàng hóa mất khỏi danh sách hàng hóa lỗi
    [Tags]      Shopee   smoke   system   live    dev  api    price
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                                ${ma_sp_kv}        ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                           shopee
    Bật đồng bộ giá                                                            shopee
    Mapping hàng hóa trên sàn                                                  ${sp_shopee_1}     ${ma_sp_kv}
    Thay đổi giá của sản phẩm                                                  ${ma_sp_kv}      0
    Chờ đến khi hàng hóa xuất hiện trong danh sách hàng hóa lỗi                ${ma_sp_kv}
    Thay đổi giá của sản phẩm                                                  ${ma_sp_kv}      50000
    Chờ đến khi hàng hóa mất khỏi danh sách lỗi                                ${ma_sp_kv}

[Shopee] Đồng bộ thành công hàng hóa qua danh sách đồng bộ lỗi
    [Tags]      Shopee   smoke   system   live    dev  api    price
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                                ${ma_sp_kv}        ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                           shopee
    Bật đồng bộ giá                                                            shopee
    Mapping hàng hóa trên sàn                                                  ${sp_shopee_1}     ${ma_sp_kv}
    Thay đổi giá của sản phẩm                                                  ${ma_sp_kv}      0
    Chờ đến khi hàng hóa xuất hiện trong danh sách hàng hóa lỗi                ${ma_sp_kv}
    Đồng bộ lại hàng hóa lỗi

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}   ${identity_id}    Get shopee channel id and identitykey id thr API      ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}      ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_shopee}      ${ma_sp_kv}
    Run keyword and ignore error        Delete product mapping shopee thr API            ${shopee_shop}    ${ma_sku_shopee}
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}      API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee    ${ma_sku_shopee}  ${ma_sp_kv}
    run keyword if      '${check}'=='False'     fail       Không mapping thành công

Kiểm tra hàng hóa nằm trong danh sách hàng hóa lỗi
    [Arguments]    ${ma_sp_kv}
    ${response}     get danh sách hàng hóa lỗi
    wait until keyword succeeds   ${retry}x    ${retry_interval}   should contain      ${response.text}      ${ma_sp_kv}

Chờ đến khi hàng hóa xuất hiện trong danh sách hàng hóa lỗi
     [Arguments]    ${ma_sp_kv}
     wait until keyword succeeds   ${retry}x    ${retry_interval}    Kiểm tra hàng hóa nằm trong danh sách hàng hóa lỗi        ${ma_sp_kv}

Kiểm tra hàng hóa không nằm trong danh sách hàng hóa lỗi
    [Arguments]    ${ma_sp_kv}
    ${response}     get danh sách hàng hóa lỗi
    should not contain    ${response.text}      ${ma_sp_kv}

Chờ đến khi hàng hóa mất khỏi danh sách lỗi
    [Arguments]    ${ma_sp_kv}
    wait until keyword succeeds   ${retry}x    ${retry_interval}    Kiểm tra hàng hóa không nằm trong danh sách hàng hóa lỗi     ${ma_sp_kv}




