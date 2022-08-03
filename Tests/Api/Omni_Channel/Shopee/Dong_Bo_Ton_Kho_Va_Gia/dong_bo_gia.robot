*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/api_lich_su_thao_tac.robot
Resource    ../../../../../Common/Lib/common_keywords.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    ../../../../Omni_Channel/Shopee/Hang_Hoa/Dong_Bo_Ton_Kho_Va_Gia/dong_bo_ton_kho_va_gia_kw.robot
Suite Setup        Login qua API
*** Variables ***
${ma_sku_shopee}     AUTOinventoryCaseShopee
${ma_sp_kv}          AUTOinventoryCase1
######### KOL_7693 ####
${sku_sp_san_kv_7693}           kol7693SHOPEEinve478
${ten_sp_KV_7693}              hh đồng bộ tồn shopee 1vsn 988
###### KOL-10181 ###
${sku_sp_01_san_10181}             10181shopeelhdiqio783
${sku_sp_02_san_10181}             kolShopee1VN10181
#####kol-10176#####
${SKU_ma_hh_san_KV}                     butbi10176combo            # tc check mapping trùng sku

####KOL-10175###
${ma_sp_kv_10175}           AUTOShopeeMapping
${ma_sp_kv1_10175}          inventory10180as
${ten_sp_kv}          AUTO mapping shopee
${ten_nhom}           auto_test

${id_bang_gia_chung}            0
*** Test Cases ***
[Shopee] Đồng bộ giá bán trên shopee
    [Tags]    KOL-1624  shopee   smoke   system   live    dev    quick  api    price
    [Setup]    Kiểm tra hàng hóa KV đã được tạo             ${ma_sp_kv}        ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        shopee
    Bật đồng bộ giá                                         shopee
    Mapping hàng hóa trên sàn                               ${ma_sku_shopee}  ${ma_sp_kv}
    Thay đổi giá của sản phẩm                               ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Shopee thông qua API

[Shopee] Thêm hàng hóa vào bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn rồi mở đồng bộ giá bán
    [Tags]    KOL-7708    shopee     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync2        AUTOPriceSync
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      5000
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

[Shopee] Xóa hàng hóa khỏi bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7707    shopee     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync2        AUTOPriceSync
    Lấy giá của hàng hóa trên sàn tmdt          14234788610
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn       14234788610

[Shopee] Mở đồng bộ giá bán sau đó thêm hàng hóa vào bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7706    shopee     system    live   dev   quick   api
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync2        AUTOPriceSync
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      10000
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

[Shopee] Đồng bộ giá bán trên shopee với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7705    shopee     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_chung}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync2        AUTOPriceSync
    Thay đổi giá của sản phẩm       AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

[Shopee] Xóa hàng hóa khỏi bảng giá thiết lập
    [Tags]    KOL-7704    shopee     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    Lấy giá của hàng hóa trên sàn tmdt          14234788610
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn       14234788610

[Shopee] Thêm hàng hóa vào bảng giá thiết lập
    [Tags]    KOL-7703    shopee     system    live   dev   quick   api
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

[Shopee] Thay đổi bảng giá đồng bộ trên shopee
    [Tags]    KOL-7702    shopee     system    live   dev   quick   api
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

*** Keywords ***
Kiểm tra hàng hóa đã mapping
    [Arguments]    ${sku_sp_san}    ${ma_hh_kv}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra hàng hóa đã mapping qua API
    [Arguments]    ${sku_sp_san}     ${ma_hh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã mapping    ${sku_sp_san}    ${ma_hh_kv}

Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}    ${identitykey_id}  Get shopee channel id and identitykey id thr API    ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_shopee}      ${ma_sp_kv}
    Run keyword and ignore error            wait until keyword succeeds    3x   5s  Xóa mapping HH Shopee bằng sản phẩm trên sàn            ${shopee_shop}   ${ma_sku_shopee}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee          ${ma_sku_shopee}     ${ma_sp_kv}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}                  generate random string      6   [NUMBERS]
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Kiểm tra đồng bộ giá trên Shopee thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Shopee

Kiểm tra đồng bộ giá trên Shopee
    [Arguments]     ${item_id}=${ma_sku_shopee}
    ${get_map_id}   ${get_item_id}   ${get_parent_item_id}     Get map id, item id, parent item id in Shopee by item sku thr API     ${shopee_shop}    ${item_id}
    ${response}     Get item information via shopee api     ${get_item_id}
    should be equal as numbers   ${response.json()['item']['price']}  ${gia_moi}