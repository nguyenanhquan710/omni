*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup          Run keywords       Login qua API
...                  AND                Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}           ${ten_sp_kv}
...                  AND                Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv_1}         ${ten_sp_kv_1}

*** Variables ***
${ten_sp_kv}          AUTO mapping hh 1n lazada
${ma_sp_kv}           jasdi03
${ten_sp_kv_1}        AUTO not mapping hh 1n lazada
${ma_sp_kv_1}         autonotmapping1nlazada
${ma_sku_lazada}      jasdi03

${ma_sku_lazada_2}    jasdi02
${ten_sp_kv_2}        AUTO xoa mapping hh 1n lazada
${ma_sp_kv_2}         autodeletemapping1nlazada

${ma_sku_lazada_3}    jasdi04
${ten_sp_kv_3}        AUTO mapping hh 1n lazada
${ma_sp_kv_3}         automapping1nlazada

*** Test Cases ***
[Lazada] Kiểm tra mapping 1-n khi Tắt "Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU" bằng cách thêm mới hàng hóa kv tại Thiết lập cửa hàng
    [Tags]    KOL-15421  lazada    system   live    dev   api    mapping
    Lấy thông tin cấu hình thiết lập                                        lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada                  auto_mapping_product=${False}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV                        ${ma_sku_lazada}        ${ma_sp_kv_1}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          ${ma_sku_lazada}        ${ma_sp_kv_1}
    Kiểm tra hàng hóa đã liên kết ở DMHH                                    ${ma_sku_lazada}        ${ma_sp_kv_1}

[Lazada] Kiểm tra mapping 1-n khi Tắt "Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU" bằng cách Sửa mã hàng KV trùng SKU trên sàn
    [Tags]    KOL-15422  lazada    system   live    dev   api    mapping
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_sp_kv_2}           ${ten_sp_kv_2}
    Lấy thông tin cấu hình thiết lập                                        lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada                  auto_mapping_product=${False}
    Xóa mapping hàng hóa trên kiotviet                                      ${ma_sku_lazada_2}
    Thay đổi mã hàng hóa                                                    ${ma_sp_kv_2}           ${ma_sku_lazada_2}
    Kiểm tra hàng hóa chưa mapping                                          ${ma_sku_lazada_2}
    Kiểm tra hàng hóa chưa liên kết ở DMHH                                  ${ma_sku_lazada_2}
    [Teardown]     run keyword and ignore error   Delete product thr api    ${ma_sku_lazada_2}

[Lazada] Kiểm tra chức năng xóa liên kết tại Danh sách liên kết Omni và Pos khi bật Tự động liên kết
    [Tags]    KOL-15431  lazada    system   live    dev   api    mapping
    Xóa mapping hàng hóa trên kiotviet                                      ${ma_sku_lazada}
    Lấy thông tin cấu hình thiết lập                                        lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada                  auto_mapping_product=${True}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          ${ma_sku_lazada}        ${ma_sp_kv}
    Xóa mapping hàng hóa trên kiotviet                                      ${ma_sku_lazada_2}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          ${ma_sku_lazada}        ${ma_sp_kv}
    [Teardown]    Run keywords      Lấy thông tin cấu hình thiết lập        lazada
    ...     AND                     Tùy chỉnh đồng bộ mapping hàng hóa      lazada                  auto_mapping_product=${False}

[Lazada] Kiểm tra case thêm nhiều liên kết tại Danh sách liên kết ở Pos và Omni
    [Tags]    KOL-15435  lazada    system   live    dev   api    mapping
    Xóa mapping hàng hóa trên kiotviet                                      ${ma_sku_lazada}
    Xóa mapping hàng hóa trên kiotviet                                      ${ma_sku_lazada_2}
    Lấy thông tin cấu hình thiết lập                                        lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada                  auto_mapping_product=${False}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV                        ${ma_sku_lazada}        ${ma_sp_kv_1}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV                        ${ma_sku_lazada_2}      ${ma_sp_kv_1}
    Thay đổi tồn của sản phẩm mapping 1n                                    ${ma_sp_kv_1}
    Kiểm tra tồn được phân phối tương ứng                                   ${ma_sku_lazada}        ${ma_sku_lazada_2}

[Lazada] Kiểm tra hủy bỏ liên kết 1-n khi bật Xóa liên kết hàng hóa nếu mã hàng thay đổi bằng cách Update mã hàng hóa ở KV
    [Tags]    KOL-15416  lazada    system   live    dev   api    mapping
    Lấy thông tin cấu hình thiết lập                                        lazada
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi                lazada                  auto_delete_mapping_product=${True}
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_sku_lazada_2}      ${ma_sku_lazada_2}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV                        ${ma_sku_lazada_2}      ${ma_sku_lazada_2}
    Thay đổi mã hàng hóa                                                    ${ma_sku_lazada_2}      maskulzd15416
    Kiểm tra hàng hóa chưa mapping                                          ${ma_sku_lazada_2}
    Kiểm tra hàng hóa chưa liên kết ở DMHH                                  ${ma_sku_lazada_2}
    [Teardown]     Run keywords     run keyword and ignore error            Delete product thr api  maskulzd15416
    ...             AND             run keyword and ignore error            Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${ma_sku_lazada_2}
    ...            AND              Lấy thông tin cấu hình thiết lập        lazada
    ...            AND              Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi        lazada              auto_delete_mapping_product=${False}

[Lazada] Kiểm tra mapping 1-n khi Bật "Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU" bằng cách update mã hàng ở KV trùng sku trên sàn
    [Tags]    KOL-15415  lazada    system   live    dev   api    mapping
    [Setup]    run keyword and ignore error    Delete product thr api  ${ma_sku_lazada_3}
    Xóa mapping hàng hóa trên kiotviet                                      ${ma_sku_lazada_2}
    Xóa mapping hàng hóa trên kiotviet                                      ${ma_sku_lazada_3}
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_sp_kv_3}           ${ten_sp_kv_3}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV                        ${ma_sku_lazada_2}      ${ma_sp_kv_3}
    Lấy thông tin cấu hình thiết lập                                        lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada                  auto_mapping_product=${True}
    Lấy thông tin cấu hình thiết lập                                        lazada
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi                lazada                  auto_delete_mapping_product=${False}
    Lấy thông tin cấu hình thiết lập                                        lazada
    Bật đồng bộ tồn                                                         lazada
    Lấy thông tin cấu hình thiết lập                                        lazada
    Bật đồng bộ giá                                                         lazada      0
    Thay đổi mã hàng hóa                                                    ${ma_sp_kv_3}           ${ma_sku_lazada_3}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          ${ma_sku_lazada_2}      ${ma_sku_lazada_3}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          ${ma_sku_lazada_3}      ${ma_sku_lazada_3}
    Thay đổi tồn của sản phẩm mapping 1n                                    ${ma_sku_lazada_3}
    Thay đổi giá của sản phẩm mapping 1n                                    ${ma_sku_lazada_3}
    Kiểm tra tồn được phân phối tương ứng                                   ${ma_sku_lazada_2}      ${ma_sku_lazada_3}
    Kiểm tra đồng bộ giá trên Lazada thông qua API                          ${ma_sku_lazada_2}
    Kiểm tra đồng bộ giá trên Lazada thông qua API                          ${ma_sku_lazada_3}
    [Teardown]     Run keywords     run keyword and ignore error            Delete product thr api  ${ma_sku_lazada_3}
    ...            AND              Lấy thông tin cấu hình thiết lập        lazada
    ...            AND              Tùy chỉnh đồng bộ mapping hàng hóa      lazada          auto_mapping_product=${False}

[Lazada] Kiểm tra hủy bỏ liên kết 1-n khi bật "Xóa liên kết hàng hóa nếu mã hàng thay đổi" bằng cách Update mã hàng hóa ở KV
    [Tags]    KOL-15411  lazada    system   live    dev   api    mapping
    Xóa mapping hàng hóa trên kiotviet                                      ${ma_sku_lazada_2}
    Lấy thông tin cấu hình thiết lập                                        lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada                  auto_mapping_product=${True}
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_sku_lazada_2}      ${ma_sku_lazada_2}      gia_ban=100000    ton=1000
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          ${ma_sku_lazada_2}      ${ma_sku_lazada_2}
    Kiểm tra hàng hóa đã liên kết ở DMHH                                    ${ma_sku_lazada_2}      ${ma_sku_lazada_2}
    Kiểm tra đồng bộ tồn và giá                                             ${ma_sku_lazada_2}      gia_ban=100000          ton=1000
    [Teardown]     Run keywords     Lấy thông tin cấu hình thiết lập        lazada
    ...            AND              Tùy chỉnh đồng bộ mapping hàng hóa      lazada                  auto_mapping_product=${False}
    ...            AND              Xóa mapping hàng hóa trên kiotviet      ${ma_sku_lazada_2}
    ...            AND              run keyword and ignore error            Delete product thr api  ${ma_sku_lazada_2}

[Lazada] Kiểm tra hủy bỏ liên kết khi bật "Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi" bằng cách Sửa Mã hàng KV trùng với sku khác
    [Tags]    KOL-15417  lazada    system   live    dev   api    mapping
    Xóa mapping hàng hóa trên kiotviet                                      ${ma_sku_lazada}
    Lấy thông tin cấu hình thiết lập                                        lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada                  auto_mapping_product=${True}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          ${ma_sku_lazada}        ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                        lazada
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi                lazada                  auto_delete_mapping_product=${True}
    Thay đổi mã hàng hóa                                                    ${ma_sp_kv}             ${ma_sku_lazada_2}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          ${ma_sku_lazada_2}      ${ma_sku_lazada_2}
    Kiểm tra hàng hóa chưa mapping                                          ${ma_sku_lazada}
    [Teardown]     Run keywords     Lấy thông tin cấu hình thiết lập        lazada
    ...            AND              Tùy chỉnh đồng bộ mapping hàng hóa      lazada                  auto_mapping_product=${False}
    ...            AND              Lấy thông tin cấu hình thiết lập        lazada
    ...            AND              Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi        lazada              auto_delete_mapping_product=${False}
    ...            AND              Xóa mapping hàng hóa trên kiotviet      ${ma_sku_lazada_2}
    ...            AND              run keyword and ignore error            Delete product thr api  ${ma_sku_lazada_2}
    ...            AND              Kiểm tra hàng hóa KV đã được tạo        ${ma_sp_kv}             ${ten_sp_kv}

[Lazada] Kiểm tra mapping 1-n khi bật "Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU" bằng cách thêm mới hàng hóa kv tại DMHH có mã trùng với 1 sku đang có liên kết
    [Tags]    KOL-15412  lazada    system   live    dev   api    mapping
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_sp_kv_2}           ${ten_sp_kv_2}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV                        ${ma_sku_lazada_2}      ${ma_sp_kv_2}
    Lấy thông tin cấu hình thiết lập                                        lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada                  auto_mapping_product=${True}
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_sku_lazada_2}      ${ma_sku_lazada_2}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          ${ma_sku_lazada_2}      ${ma_sp_kv_2}
    [Teardown]     Run keywords     Lấy thông tin cấu hình thiết lập        lazada
    ...            AND              Tùy chỉnh đồng bộ mapping hàng hóa      lazada                  auto_mapping_product=${False}
    ...            AND              run keyword and ignore error            Delete product thr api  ${ma_sku_lazada_2}

*** Keywords ***
Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    wait until keyword succeeds     ${retry}x    ${retry_interval}      Kiểm tra hh KV đã liên kết  ${sku_sp_san}    ${ma_hh_KV}

Kiểm tra hh KV đã liên kết
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada            ${lazada_shop}        ${sku_sp_san}
    should contain       ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết
    [Arguments]    ${ma_sku_hh_san}    ${ma_hh_kv}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada     ${lazada_shop}    ${ma_sku_hh_san}
    should not contain    ${res.text}     "KvProductSku":"${ma_hh_kv}"
    should contain    ${res.text}     "KvProductSku":""

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada           ${lazada_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     wait until keyword succeeds    3x     5s      Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${sku_sp_san}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn        lazada
    ${channel_id}     Get lazada channel id thr API    ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}

Xóa mapping hàng hóa trên kiotviet
    [Arguments]    ${sku_sp_san}
    run keyword and ignore error    Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${sku_sp_san}

Mapping hàng hóa trên sàn Lazada với sản phẩm KV
    [Arguments]    ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error    Xóa mapping HH Lazada bằng sản phẩm trên sàn      ${lazada_shop}   ${ma_Sku_sp_san}
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada   ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword if    '${check}'=='False'    Fail    Không mapping thành công

Kiểm tra hàng hóa đã đồng bộ
    ${item_id}  ${parent_item_id}  ${item_sku}  Get item id and parent item id in Lazada by kv product name     ${lazada_shop}   ${ten_sp_kv}
    should be equal as strings    ${ma_sp_kv}      ${item_sku}

Kiểm tra hàng hóa đã đồng bộ qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã đồng bộ

Thay đổi mã hàng hóa
    [Arguments]    ${ma_sp_kv}  ${ma_sp_kv_new}
    Update product thr API      none  ${ma_sp_kv}  ${ma_sp_kv_new}  none  none

Thay đổi tồn của sản phẩm mapping 1n
    [Arguments]    ${ma_sp_kv}
    ${ton_moi}    generate random string    3   123456789
    Update product thr API      none  ${ma_sp_kv}  none  none  ${ton_moi}
    ${ton_1}    evaluate    ${ton_moi}//2
    ${ton_2}    evaluate    ${ton_moi}-${ton_1}
    ${list_ton}     create list    ${ton_1}     ${ton_2}
    set test variable    ${list_ton}        ${list_ton}
    set test variable    ${ton_moi}         ${ton_moi}

Thay đổi giá của sản phẩm mapping 1n
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}    generate random string    6   123456789
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none
    set test variable    ${gia_moi}         ${gia_moi}

Kiểm tra tồn được phân phối tương ứng
    [Arguments]    ${ma_sku_lazada_1}       ${ma_sku_lazada_2}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra tồn phân phối      ${ma_sku_lazada_1}       ${ma_sku_lazada_2}

Kiểm tra tồn phân phối
    [Arguments]    ${ma_sku_lazada_1}       ${ma_sku_lazada_2}
    ${res}     api_lazada.API GET thông tin hàng hóa trên sàn Lazada      ${lazada_shop}    ${ma_sku_lazada_1}
    ${item_id}      get value from json     ${res.json()}     $.Data..ItemId
    ${parent_item_id}    get value from json     ${res.json()}    $.Data..ParentItemId
    ${res}     Get item information via Lazada api     ${parent_item_id}[0]   ${item_id}[0]
    ${ton_sku_1}   set variable    ${res.json()['data']['skus'][0]['quantity']}
    ${res}     api_lazada.API GET thông tin hàng hóa trên sàn Lazada      ${lazada_shop}    ${ma_sku_lazada_2}
    ${item_id}      get value from json     ${res.json()}     $.Data..ItemId
    ${parent_item_id}    get value from json     ${res.json()}    $.Data..ParentItemId
    ${res}     Get item information via Lazada api     ${parent_item_id}[0]   ${item_id}[0]
    ${ton_sku_2}   set variable    ${res.json()['data']['skus'][0]['quantity']}
    list should contain value      ${list_ton}          ${ton_sku_1}
    list should contain value      ${list_ton}          ${ton_sku_2}
    ${tong_ton_sku}   evaluate     ${ton_sku_1}+${ton_sku_2}
    should be equal                '${tong_ton_sku}'      '${ton_moi}'

Kiểm tra đồng bộ giá trên Lazada thông qua API
    [Arguments]    ${ma_sku_lzd}
    ${item_id}   ${parent_item_id}      Get item id in Lazada by product SKU code thr API     ${lazada_shop}   ${ma_sku_lzd}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Lazada    ${item_id}   ${parent_item_id}

Kiểm tra đồng bộ giá trên Lazada
    [Arguments]    ${item_id}   ${parent_item_id}
    ${response}     Get item information via lazada api     ${parent_item_id}   ${item_id}
    should be equal as numbers     ${response.json()['data']['skus'][0]['price']}  ${gia_moi}

Kiểm tra hàng hóa chưa mapping
    [Arguments]    ${sku_sp_san}
    ${retry_fail}     evaluate     ${retry}-1
    FOR     ${i}    IN RANGE     ${retry}
        ${res}    API GET thông tin hàng hóa trên sàn Lazada           ${lazada_shop}       ${sku_sp_san}
        ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
        exit for loop if     ${check}
        run keyword if    '${check}'=='False'    sleep    ${retry_interval}
        run keyword if    ${i}=='${retry_fail}'    fail    Không hủy mapping hàng hóa ${sku_sp_san}
    END

Kiểm tra hàng hóa chưa liên kết ở DMHH
    [Arguments]    ${ma_sp_kv}
    ${response}     Lấy thông tin liên kết kênh bán tại danh mục hàng hóa   ${ma_sp_kv}
    should not contain    ${response.text}      "TypeName":"Lazada"

Kiểm tra hàng hóa đã liên kết ở DMHH
    [Arguments]    ${ma_sku_lazada}     ${ma_sp_kv}
    ${response}     Lấy thông tin liên kết kênh bán tại danh mục hàng hóa   ${ma_sp_kv}
    should contain        ${response.text}      "ProductSku":"${ma_sku_lazada}"

Kiểm tra đồng bộ tồn và giá
    [Arguments]    ${ma_sku_lazada}     ${gia_ban}      ${ton}
    ${item_id}   ${parent_item_id}      Get item id in Lazada by product SKU code thr API     ${lazada_shop}   ${ma_sku_lazada}
    wait until keyword succeeds    ${retry}x     ${retry_interval}      Kiểm tra đồng bộ tồn và giá lên sàn tmdt    ${item_id}   ${parent_item_id}     ${gia_ban}      ${ton}


Kiểm tra đồng bộ tồn và giá lên sàn tmdt
    [Arguments]    ${item_id}   ${parent_item_id}     ${gia_ban}      ${ton}
    ${response}     Get item information via lazada api     ${parent_item_id}   ${item_id}
    should be equal as numbers     ${response.json()['data']['skus'][0]['price']}       ${gia_ban}
    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}    ${ton}