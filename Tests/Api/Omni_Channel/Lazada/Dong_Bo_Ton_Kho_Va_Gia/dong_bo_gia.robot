*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    ../../../../Omni_Channel/Shopee/Hang_Hoa/Dong_Bo_Ton_Kho_Va_Gia/dong_bo_ton_kho_va_gia_kw.robot

Suite Setup        Login qua API
*** Variables ***
${ma_sku_lazada}              AUTOinventoryCaseLazada
${ten_sp_kv}                  AUTOinventoryCaseLazada
${ten_sp_lazada_sp1}          AUTOinventoryCaseLazada
${ma_sp_kv}                   AUTOinventoryCaseLazada
${id_sp_kv}                   1727020
#${id_hang_hoa_lazada_sp1}     1970211374
#${id_hang_hoa_lazada_sp2}     1970150943
${seller_sku_hang_hoa}        6426291808
${id_bang_gia_chung}          0


*** Test Cases ***
[Lazada] Đồng bộ giá bán trên lazada
    [Tags]    KOL-1624  KOL-1553   lazada   smoke   system   live    dev    quick  api    price
    Lấy thông tin cấu hình thiết lập            lazada
    Bật đồng bộ giá                             lazada
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV          ${ma_sku_lazada}      ${ma_sp_kv}
    Thay đổi giá của sản phẩm                   ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

[Lazada] Thêm hàng hóa vào bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn rồi mở đồng bộ giá bán
    [Tags]    KOL-7708    lazada     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            lazada
    Bật đồng bộ giá                             lazada
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV     ${ma_sku_lazada}      ${ma_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      5000
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}      ${id_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_sp_kv}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Lấy item id của sản phẩm                    ${lazada_shop}   ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

[Lazada] Xóa hàng hóa khỏi bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7707    lazada     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            lazada
    Bật đồng bộ giá                             lazada      ${id_bang_gia_AutoPricebook}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV     ${ma_sku_lazada}      ${ma_sp_kv}
    Lấy giá của hàng hóa trên sàn tmdt          14234788610
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    Lấy item id của sản phẩm                    ${lazada_shop}   ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

[Lazada] Mở đồng bộ giá bán sau đó thêm hàng hóa vào bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7706    lazada     system    live   dev   quick   api
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_sp_kv}
    Lấy thông tin cấu hình thiết lập            lazada
    Bật đồng bộ giá                             lazada      ${id_bang_gia_AutoPricebook}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV     ${ma_sku_lazada}      ${ma_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      10000
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_sp_kv}
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Lấy item id của sản phẩm                    ${lazada_shop}   ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

[Lazada] Đồng bộ giá bán trên shopee với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7705    lazada     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            lazada
    Bật đồng bộ giá                             lazada      ${id_bang_gia_chung}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV     ${ma_sku_lazada}      ${ma_sp_kv}
    Thay đổi giá của sản phẩm       AUTOPriceSync
    Lấy item id của sản phẩm                    ${lazada_shop}   ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

[Lazada] Xóa hàng hóa khỏi bảng giá thiết lập
    [Tags]    KOL-7704    lazada     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            lazada
    Bật đồng bộ giá                             lazada      ${id_bang_gia_AutoPricebook}
    Lấy item id của sản phẩm                    ${lazada_shop}   ${ma_sp_kv}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV     ${ma_sku_lazada}      ${ma_sp_kv}
    Lấy giá của hàng hóa trên sàn tmdt lazada   ${lazada_shop}     ${ma_sku_lazada}
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn lazada      ${lazada_shop}     ${ma_sku_lazada}

[Lazada] Thêm hàng hóa vào bảng giá thiết lập
    [Tags]    KOL-7703    lazada     system    live   dev   quick   api
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_sp_kv}
    Lấy thông tin cấu hình thiết lập            lazada
    Bật đồng bộ giá                             lazada      ${id_bang_gia_AutoPricebook}        ${id_bang_gia_AutoPricebook}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV     ${ma_sku_lazada}      ${ma_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_sp_kv}
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        ${ten_sp_kv}
    Lấy item id của sản phẩm                    ${lazada_shop}   ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

[Lazada] Thay đổi bảng giá đồng bộ trên lazada
    [Tags]    KOL-7702    lazada     system    live   dev   quick   api
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}      ${id_sp_kv}
    Lấy thông tin cấu hình thiết lập            lazada
    Bật đồng bộ giá                             lazada      ${id_bang_gia_AutoPricebook}
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV     ${ma_sku_lazada}      ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        ${ten_sp_kv}
    Lấy item id của sản phẩm                    ${lazada_shop}   ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get lazada channel id thr API    ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}
    sleep    10s

Mapping hàng hóa trên sàn
    [Arguments]    ${lazada_shop}   ${ma_sku_lazada}      ${ma_sp_kv}       ${item_sku}     ${item_id}
    run keyword and ignore error          Delete product mapping Lazada                    ${lazada_shop}   ${ma_sp_kv}       ${item_id}
    Mapping product with Lazada thr API              ${lazada_shop}   ${ma_sku_lazada}  ${ma_sp_kv}   ${item_sku}  ${ten_sp_kv}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}                  generate random string      6   123456789
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${ton_moi}                  generate random string      3   [NUMBERS]
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Lấy item id của sản phẩm
    [Arguments]    ${lazada_shop}   ${ma_sp_kv}
    ${item_id}  ${parent_item_id}  ${item_sku}  Get item id and parent item id in Lazada by kv product name     ${lazada_shop}   ${ma_sp_kv}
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
    ${retry}    evaluate    ${retry}+1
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
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada   ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword if    '${check}'=='False'    Fail    Không mapping thành công

Xóa mapping hàng hóa bằng sản phẩm trên sàn Lazada
    [Arguments]    ${input_shop_lzd}     ${ma_Sku_sp_san}
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Xóa mapping HH Lazada bằng sản phẩm trên sàn      ${input_shop_lzd}     ${ma_Sku_sp_san}
    run keyword if    '${check}'=='False'    Fail    Không mapping thành công

Lấy giá của hàng hóa trên sàn tmdt lazada
    [Arguments]     ${lazada_shop}     ${sku_sp_san}
    ${response}     API GET thông tin hàng hóa trên sàn Lazada     ${lazada_shop}     ${sku_sp_san}      # có thể truyền tên HH hoặc mã ID sản phẩm
    set test variable    ${gia_cu}     ${response.json()['Data'][0]['Price']}

Kiểm tra giá của hàng hóa không đồng bộ lên sàn lazada
    [Arguments]     ${lazada_shop}     ${sku_sp_san}
    ${response}     API GET thông tin hàng hóa trên sàn Lazada     ${lazada_shop}     ${sku_sp_san}      # có thể truyền tên HH hoặc mã ID sản phẩm
    should be equal    ${gia_cu}     ${response.json()['Data'][0]['Price']}