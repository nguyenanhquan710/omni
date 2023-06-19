*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup       Login qua API
Test Setup        run keywords      Kiểm tra bảng giá đã được tạo              AutoPricebook
...                AND              Kiểm tra bảng giá đã được tạo              lazada
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}         ${ma_sp_kv}
*** Variables ***
${ma_sku_lazada}              AUTOinventoryCaseLazada
${ten_sp_lazada}              AUTOinventoryCaseLazada
${ma_sp_kv}                   AUTOinventoryCaseLazada

*** Test Cases ***
[Lazada] Đồng bộ giá bán trên lazada theo bảng giá chung
    [Tags]    KOL-1626    lazada   smoke   system   live    dev  api    price
    [Setup]    Kiểm tra hàng hóa KV đã được tạo             ${ma_sp_kv}           ${ten_sp_lazada}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV        ${ma_sku_lazada}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        lazada
    Bật đồng bộ giá                                         lazada
    Lấy item id của sản phẩm                                ${lazada_shop}        ${ma_sp_kv}
    Thay đổi giá của sản phẩm                               ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

[Lazada] Thay đổi bảng giá đồng bộ trên lazada
    [Tags]    KOL-7683     lazada     system    live   dev  api    price
    Lấy id hàng hóa trên KV                                 ${ma_sp_kv}
    Lấy id bảng giá                                         AutoPricebook
    Xóa hàng hóa khỏi bảng giá qua API                      ${pricebook_id}      ${id_sp_kv}            ${ma_sp_kv}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV        ${ma_sku_lazada}     ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        lazada
    Bật đồng bộ giá                                         lazada               ${pricebook_id}        ${pricebook_id}
    Thêm mới hàng hóa vào bảng giá qua API                  ${pricebook_id}      ${id_sp_kv}            ${ma_sp_kv}
#    Thay đổi giá bán theo VND trong bảng giá qua API        AutoPricebook        20000                  ${pricebook_id}
    Thay đổi giá bán trong bảng giá bằng việc cộng trừ VNĐ theo giá chung       AutoPricebook        20000        ${pricebook_id}    ${ma_sp_kv}
    Get giá hàng hóa trong bảng giá qua API                 ${pricebook_id}       ${ma_sp_kv}
    Lấy item id của sản phẩm                                ${lazada_shop}       ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

[Lazada] Thêm hàng hóa vào bảng giá thiết lập
    [Tags]    KOL-7684    lazada     system    live   dev  api     price
    Lấy id hàng hóa trên KV                                 ${ma_sp_kv}
    Lấy id bảng giá                                         AutoPricebook
    Xóa hàng hóa khỏi bảng giá qua API                      ${pricebook_id}       ${id_sp_kv}            ${ma_sp_kv}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV        ${ma_sku_lazada}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        lazada
    Bật đồng bộ giá                                         lazada                ${pricebook_id}        ${pricebook_id}
    Thay đổi giá bán theo VND trong bảng giá qua API        AutoPricebook         5000                   ${pricebook_id}
    Thêm mới hàng hóa vào bảng giá qua API                  ${pricebook_id}       ${id_sp_kv}            ${ma_sp_kv}
    Get giá hàng hóa trong bảng giá qua API                 ${pricebook_id}       ${ma_sp_kv}
    Lấy item id của sản phẩm                                ${lazada_shop}        ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

[Lazada] Xóa hàng hóa khỏi bảng giá thiết lập
    [Tags]    KOL-7685    lazada     system    live   dev  api     price
    Lấy id hàng hóa trên KV                                     ${ma_sp_kv}
    Lấy id bảng giá                                             AutoPricebook
    Thêm mới hàng hóa vào bảng giá qua API                      ${pricebook_id}       ${id_sp_kv}         ${ma_sp_kv}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV            ${ma_sku_lazada}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                            lazada
    Bật đồng bộ giá                                             lazada                ${pricebook_id}     ${pricebook_id}
    Xóa hàng hóa khỏi bảng giá qua API                          ${pricebook_id}       ${id_sp_kv}         ${ma_sp_kv}
    Lấy item id của sản phẩm                                    ${lazada_shop}        ${ma_sp_kv}
    Kiểm tra giá của hàng hóa trên sàn đã đồng bộ về bảng giá chung                   ${ma_sp_kv}
    Lấy giá của hàng hóa trên sàn tmdt lazada
    Thay đổi giá bán theo VND trong bảng giá qua API            AutoPricebook      20000                  ${pricebook_id}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn lazada

[Lazada] Kiểm tra đồng bộ giá bán khi liên kết hàng hóa
    [Tags]    KOL-10274    lazada     system    live   dev  api     price
    Lấy id hàng hóa trên KV                                     ${ma_sp_kv}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV            ${ma_sku_lazada}   ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                            lazada
    Bật đồng bộ giá                                             lazada
    Lấy item id của sản phẩm                                    ${lazada_shop}        ${ma_sp_kv}
    Kiểm tra đồng bộ giá khi vừa liên kết hàng hóa              ${ma_sp_kv}

[Lazada] Kiểm tra đồng bộ giá bán khi thay đổi bảng giá đồng bộ
    [Tags]    KOL-10275    lazada     system    live   dev  api     price
    Lấy id hàng hóa trên KV                                     ${ma_sp_kv}
    Lấy id bảng giá                                             AutoPricebook
    Thêm mới hàng hóa vào bảng giá qua API                      ${pricebook_id}       ${id_sp_kv}     ${ma_sp_kv}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV            ${ma_sku_lazada}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                            lazada
    Bật đồng bộ giá                                             lazada
    Lấy thông tin cấu hình thiết lập                            lazada
    Bật đồng bộ giá                                             lazada                ${pricebook_id}        ${pricebook_id}
    Get giá hàng hóa trong bảng giá qua API                     ${pricebook_id}       ${ma_sp_kv}
    Lấy item id của sản phẩm                                    ${lazada_shop}        ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

#[Lazada] Kiểm tra đồng bộ giá bán khi import hàng hóa
#    [Tags]    KOL-10276    lazada     system    live   dev  api     price

#[Lazada] Kiểm tra đồng bộ giá khi ngừng hoạt động bảng giá
#    [Documentation]    TC manual sai, chờ confirm lại
#    [Tags]    KOL-10277    lazada     system    live   dev    api     price
#    Kiểm tra bảng giá đã được tạo                               lazada
#    Lấy id hàng hóa trên KV                                     ${ma_sp_kv}
#    Lấy id bảng giá                                             lazada
#    Thêm mới hàng hóa vào bảng giá qua API                      ${pricebook_id}       ${id_sp_kv}
#    Mapping hàng hóa trên sàn Lazada với sản phẩm KV            ${ma_sku_lazada}      ${ma_sp_kv}
#    Lấy thông tin cấu hình thiết lập                            lazada
#    Bật đồng bộ giá                                             lazada                ${pricebook_id}        ${pricebook_id}
#    Ngừng hoạt động bảng giá                                    lazada
#    sleep    10s
#    Lấy item id của sản phẩm                                    ${lazada_shop}        ${ma_sp_kv}
#    Lấy giá của hàng hóa trên sàn tmdt lazada
#    Thay đổi giá của sản phẩm                                   ${ma_sp_kv}
#    Kiểm tra đồng bộ giá trên Lazada thông qua API
#    [Teardown]   run keyword   Active hoạt động bảng giá        lazada

[Lazada] Kiểm tra đồng bộ giá khi update giá tại "Thiết lập giá"
    [Tags]    KOL-10278    lazada     system    live   dev  api     price
    Lấy id hàng hóa trên KV                                     ${ma_sp_kv}
    Lấy id bảng giá                                             AutoPricebook
    Thêm mới hàng hóa vào bảng giá qua API                      ${pricebook_id}       ${id_sp_kv}     ${ma_sp_kv}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV            ${ma_sku_lazada}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                            lazada
    Bật đồng bộ giá                                             lazada                ${pricebook_id}        ${pricebook_id}
    Thay đổi giá bán của hàng hóa trong bảng giá                AutoPricebook         ${ma_sp_kv}
    Lấy item id của sản phẩm                                    ${lazada_shop}        ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

[Lazada] Kiểm tra đồng bộ giá khi tắt tính năng đồng bộ giá
    [Tags]    KOL-10279    lazada     system    live   dev  api     price
    Lấy id hàng hóa trên KV                                     ${ma_sp_kv}
    Lấy id bảng giá                                             AutoPricebook
    Thêm mới hàng hóa vào bảng giá qua API                      ${pricebook_id}       ${id_sp_kv}      ${ma_sp_kv}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV            ${ma_sku_lazada}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                            lazada
    Tắt đồng bộ giá                                             lazada
    Lấy item id của sản phẩm                                    ${lazada_shop}        ${ma_sp_kv}
    Lấy giá của hàng hóa trên sàn tmdt lazada
    Thay đổi giá của sản phẩm                                   ${ma_sp_kv}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn lazada

[Lazada] Kiểm tra đồng bộ giá bán khi bảng giá bị xóa
    [Tags]    KOL-10280    lazada     system    live   dev  api     price
    Kiểm tra bảng giá đã được tạo                               lazada1
    Lấy id hàng hóa trên KV                                     ${ma_sp_kv}
    Lấy id bảng giá                                             lazada1
    Thêm mới hàng hóa vào bảng giá qua API                      ${pricebook_id}       ${id_sp_kv}        ${ma_sp_kv}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV            ${ma_sku_lazada}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                            lazada
    Bật đồng bộ giá                                             lazada                ${pricebook_id}        ${pricebook_id}
    Kiểm tra hàng hóa đã đồng bộ lên sàn Lazada                 lazada1               ${ma_sp_kv}            ${ma_sku_lazada}
    Xóa bảng giá qua API                                        lazada1
    Lấy item id của sản phẩm                                    ${lazada_shop}        ${ma_sp_kv}
    Lấy giá của hàng hóa trên sàn tmdt lazada
    Thay đổi giá của sản phẩm                                   ${ma_sp_kv}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn lazada

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    lazada
    ${channel_id}     Get lazada channel id thr API    ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${lazada_shop}   ${ma_sku_lazada}      ${ma_sp_kv}       ${item_sku}     ${item_id}
    run keyword and ignore error          Delete product mapping Lazada                    ${lazada_shop}   ${ma_sp_kv}       ${item_id}
    Mapping product with Lazada thr API              ${lazada_shop}   ${ma_sku_lazada}  ${ma_sp_kv}   ${item_sku}  ${ten_sp_kv}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${response}     Get item information via lazada api     ${parent_item_id}   ${item_id}
    ${gia_moi}      evaluate           ${response.json()['data']['skus'][0]['price']}+1000
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${ton_moi}                  generate random string      3  123456789
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Lấy item id của sản phẩm
    [Arguments]    ${lazada_shop}   ${ma_sp_kv}
    ${item_id}     ${parent_item_id}  ${item_sku}  Get item id and parent item id in Lazada by kv product name     ${lazada_shop}   ${ma_sp_kv}
    set test variable    ${item_id}             ${item_id}
    set test variable    ${parent_item_id}      ${parent_item_id}
    set test variable    ${item_sku}            ${item_sku}
    [Return]    ${item_id}     ${item_sku}

Kiểm tra đồng bộ tồn kho trên Lazada thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Lazada

Kiểm tra đồng bộ tồn kho trên Lazada
    ${response}     Get item information via Lazada api     ${parent_item_id}   ${item_id}
    log    ${response.json()}
    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}   ${ton_moi}

Kiểm tra đồng bộ giá trên Lazada thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Lazada

Kiểm tra đồng bộ giá trên Lazada
    ${response}     Get item information via lazada api     ${parent_item_id}   ${item_id}
    log    ${response.json()}
    should be equal as numbers     ${response.json()['data']['skus'][0]['price']}  ${gia_moi}

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada           ${lazada_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${sku_sp_san}

Mapping hàng hóa trên sàn Lazada với sản phẩm KV
    [Arguments]    ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error    Xóa mapping HH Lazada bằng sản phẩm trên sàn      ${lazada_shop}     ${ma_Sku_sp_san}
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada   ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword if    '${check}'=='False'    Fail    Không mapping thành công

Xóa mapping hàng hóa bằng sản phẩm trên sàn Lazada
    [Arguments]    ${input_shop_lzd}     ${ma_Sku_sp_san}
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Xóa mapping HH Lazada bằng sản phẩm trên sàn      ${input_shop_lzd}     ${ma_Sku_sp_san}
    run keyword if    '${check}'=='False'    Fail    Không mapping thành công

Lấy giá của hàng hóa trên sàn tmdt lazada
    ${response}     Get item information via lazada api     ${parent_item_id}   ${item_id}
    log    ${response.json()}
    ${gia_cu}     Get Value From Json               ${response.json()}     $..data..price
    set test variable    ${gia_cu}     ${gia_cu}[0]

Kiểm tra giá của hàng hóa không đồng bộ lên sàn lazada
    sleep    30s
    ${response}     Get item information via lazada api     ${parent_item_id}   ${item_id}
    log    ${response.json()}
    ${gia_lazada}      Get Value From Json          ${response.json()}     $..data..price
    should be equal    ${gia_cu}     ${gia_lazada}[0]

Kiểm tra giá của hàng hóa trên sàn đã đồng bộ về bảng giá chung
    [Arguments]    ${ma_sp_kv}
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra đồng bộ giá theo bảng giá chung   ${ma_sp_kv}
    run keyword if    '${check}'=='False'    Fail    Giá chưa được đồng bộ về bảng giá chung

Kiểm tra đồng bộ giá theo bảng giá chung
    [Documentation]    chạy keyword "Lấy item id của sản phẩm" trước để lấy parent_item_id và item_id
    [Arguments]     ${ma_sp_kv}
    ${response}     Get item information via lazada api     ${parent_item_id}   ${item_id}
    log    ${response.json()}
    ${gia_moi}      Get Value From Json          ${response.json()}     $..data..price
    Lấy giá hàng hóa trên KV                     ${ma_sp_kv}
    should be equal    ${gia_moi}[0]       ${gia_sp_kv}

Kiểm tra đồng bộ giá khi vừa liên kết hàng hóa
    [Arguments]    ${ma_sp_kv}
    Lấy giá của hàng hóa trên sàn tmdt lazada
    Lấy giá hàng hóa trên KV                                ${ma_sp_kv}
    should be equal as numbers        ${gia_cu}             ${gia_sp_kv}

Thay đổi giá bán của hàng hóa trong bảng giá
    [Arguments]    ${ten_bang_gia}    ${ma_sp}
    ${gia_moi}                  generate random string      6   123456789
    set test variable           ${gia_moi}     ${gia_moi}
    Changing price in price book thr API    ${ten_bang_gia}    ${ma_sp}    ${gia_moi}

Kiểm tra hàng hóa mapping đã đồng bộ giá Lazada
    [Arguments]    ${ten_bang_gia}      ${ma_sp_kv}      ${ma_sku_sp_san}
    ${item_id}     ${parent_item_id}  ${item_sku}  Get item id and parent item id in Lazada by kv product name     ${lazada_shop}   ${ma_sp_kv}
    ${giaban}           Get price of product in price book thr API         ${ten_bang_gia}    ${ma_sp_kv}
    ${response}         Get item information via lazada api                ${parent_item_id}    ${item_id}
    should be equal as numbers    ${response.json()['data']['skus'][0]['price']}    ${giaban}

Kiểm tra hàng hóa đã đồng bộ lên sàn Lazada
    [Arguments]    ${ten_bang_gia}      ${ma_sp_kv}      ${ma_sku_sp_san}
    wait until keyword succeeds    ${retry}x    ${retry_interval}       Kiểm tra hàng hóa mapping đã đồng bộ giá Lazada   ${ten_bang_gia}      ${ma_sp_kv}      ${ma_sku_sp_san}

