*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Common/Lib/common_keywords.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup        Login qua API

*** Variables ***
${Sku_sp_san_1}             HANGTUDONG
${sku_hh_phan_loai}         testtongiashopee-1
${item_id_hh_phan_loai}     117803713183
${search_key}               testtongiashopee
*** Test Cases ***
[Shopee] Check case đơn chứa hàng thường có mã SKU chưa liên kết + quantity =1
    [Tags]    KOL-17290    shopee   smoke   system       dev  api    order
    [Documentation]     1. Tạo đơn hàng trên sàn vói hàng hóa không có thuộc tính và có mã SKU
    ...                 Expect : Tự động tạo hàng hóa trên KV  liên kết với hàng trên sàn và đồng bộ đơn hàng thành công
    ...                 Tạo đơn tool nên tồn trên sàn không thay đôi nên testcase đang so sánh theo tồn hiện tại trên sàn
    Lấy thông tin cấu hình thiết lập                    shopee
    Bật/Tắt đồng bộ đơn hàng                            shopee      is_sync_order=${True}       auto_create_product=${True}
    Tạo list biến đầu vào cho đơn hàng                  list_sku_san_pham           ${Sku_sp_san_1}
    Tạo list biến đầu vào cho đơn hàng                  list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                  list_gia_san_pham           20000
    Kiểm tra và xóa hàng hóa KV trước khi tạo đơn       ${shopee_shop}     @{list_sku_san_pham}
    Lấy thông tin cấu hình thiết lập                    shopee
    Tùy chỉnh đồng bộ mapping hàng hóa                  shopee     auto_mapping_product=${True}
    Tạo đơn đặt hàng trên sàn shopee                    ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                 ${ma_dh}
    Kiểm tra thông tin hàng tạo tự động đúng thông tin với hàng trên shopee    ${shopee_shop}    ${Sku_sp_san_1}     ${Sku_sp_san_1}

[Shopee] Check case KV đã tồn tại mã hàng trùng SKU sp trong đơn. Hàng hóa chưa liên kết do tắt auto mapping
    [Tags]   KOL-17295    shopee   smoke   system       dev  api    order
    [Documentation]    1. Tạo hàng hóa có mã hàng A trùng với mã SKU của hàng A1 trên shopee
    ...                2. Xóa mapping 2 hàng hóa A và A1
    ...                3. Tạo đơn với hàng A1 trên shopee
    ...                Expect:   Không tạo thêm sp ở kv và đơn hàng vào danh sách lỗi do chưa liên kết
    Lấy thông tin cấu hình thiết lập     shopee
    Bật/Tắt đồng bộ đơn hàng             shopee      is_sync_order=${True}       auto_create_product=${True}
    Lấy thông tin cấu hình thiết lập                 shopee
    Tùy chỉnh đồng bộ mapping hàng hóa               shopee     auto_mapping_product=${False}
    Kiểm tra và xóa mapping hàng hóa                 ${Sku_sp_san_1}
    Tạo list biến đầu vào cho đơn hàng               list_sku_san_pham           ${Sku_sp_san_1}
    Tạo list biến đầu vào cho đơn hàng               list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng               list_gia_san_pham           20000
    Tạo đơn đặt hàng trên sàn shopee                 ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Lấy thông tin hàng hóa trên Shopee               ${shopee_shop}     ${Sku_sp_san_1}
    Kiểm tra đơn hàng trong danh sách lỗi            ${ma_dh_kv}        Hàng hóa ${ten_hh_san} - Item variation name (${item_id_hh_san}) chưa liên kết với hàng hóa nào trên KiotViet;

[Shopee] Check case đơn chứa hàng thường Không có SKU chưa liên kết +quantity =2
   # [Tags]   KOL-17291  shopee   smoke   system       dev  api    order
    [Documentation]     1. Tạo đơn hàng trên sàn vói hàng hóa không có thuộc tính và không có SKU
    ...                 Expect : Tự động tạo hàng hóa trên KV với mã hàng =SPO+itemid liên kết với hàng trên sàn và đồng bộ đơn hàng thành công
    ...                 Tạo đơn tool nên tồn trên sàn không thay đôi nên testcase đang so sánh theo tồn hiện tại trên sàn
    Lấy thông tin cấu hình thiết lập     shopee
    Bật/Tắt đồng bộ đơn hàng             shopee      is_sync_order=${True}       auto_create_product=${True}
    Tạo list biến đầu vào cho đơn hàng               list_sku_san_pham           ${Sku_sp_san_1}
    Tạo list biến đầu vào cho đơn hàng               list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng               list_gia_san_pham           20000

[Shopee] Check case tạo đơn với 1 hàng thuộc tính
    [Documentation]     Check case tạo đơn với 1 hàng thuộc tính .Tổng 4 hàng phân loại:
    ...     hàng cùng loại chứa 2 mã SKU trùng nhau.1 hàng có SKU. 1 hàng k có mã SKU chưa liên kết
    [Tags]     KOL-17294    shopee   smoke   system       dev  api    order
    [Setup]    run keyword and ignore error         Xóa hàng hóa KV nếu có      ${sku_hh_phan_loai}
    Lấy thông tin cấu hình thiết lập                shopee
    Bật/Tắt đồng bộ đơn hàng                        shopee      is_sync_order=${True}       auto_create_product=${True}
    Lấy thông tin cấu hình thiết lập                shopee
    Tùy chỉnh đồng bộ mapping hàng hóa              shopee       ${True}
    Tạo list biến đầu vào cho đơn hàng              list_sku_san_pham           ${sku_hh_phan_loai}
    Tạo list biến đầu vào cho đơn hàng              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng              list_gia_san_pham           200000
    Tạo đơn đặt hàng trên sàn shopee                ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công             ${ma_dh}
    Kiểm tra hàng hóa đã mapping đúng sản phẩm                          ${search_key}
    Kiểm tra hàng hóa phân loại đã được tạo đúng ở KV                   ${search_key}
*** Keywords ***
Kiểm tra hàng hóa đã mapping đúng sản phẩm
    [Arguments]     ${search_key}
    ${resp1}      API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${search_key}
    ${lst_ten_hh_san}   get value from json     ${resp1.json()}     $.Data..ItemName
    ${lst_gia_hh_san}   get value from json     ${resp1.json()}     $.Data..Price
    ${lst_sku_hh_san}   get value from json     ${resp1.json()}     $.Data..ItemSku
    ${lst_ton_hh_san}   get value from json     ${resp1.json()}     $.Data..OnHand
    ${length}    get length     ${lst_ten_hh_san}
    FOR    ${i}    IN RANGE     ${length}
        Should contains    ${resp1.text}    "KvProductFullName":"${lst_ten_hh_san}[${i}]"
        Should contains    ${resp1.text}    "KvProductSku":"${lst_sku_hh_san}[${i}]"
    END

Kiểm tra hàng hóa phân loại đã được tạo đúng ở KV
    [Arguments]     ${search_key}     #search_key = keyword để tìm kiếm hàng phân loại trên sàn
    ${resp1}         API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${search_key}
    ${lst_ten_hh_san}   get value from json     ${resp1.json()}     $.Data..ItemName
    ${lst_gia_hh_san}   get value from json     ${resp1.json()}     $.Data..Price
    ${lst_sku_hh_san}   get value from json     ${resp1.json()}     $.Data..ItemSku
    ${lst_ton_hh_san}   get value from json     ${resp1.json()}     $.Data..OnHand
    ${resp2}    Tìm kiếm hàng hóa phân loại trên KV qua Api    ${search_key}
    ${length}    get length     ${lst_ten_hh_san}
    FOR    ${i}    IN RANGE     ${length}
        Should contains    ${resp2.text}    "FullName":"${lst_ten_hh_san}[${i}]"
        Should contains    ${resp2.text}    "BasePrice":${lst_gia_hh_san}[${i}]
        Should contains    ${resp2.text}    "Code":"${lst_sku_hh_san}[${i}]"
        Should contains    ${resp2.text}    "OnHand":${lst_ton_hh_san}[${i}]
    END

Xóa hàng hóa KV nếu có
    [Arguments]    ${search_key}
    Lấy thông tin cấu hình thiết lập                shopee
    Tùy chỉnh đồng bộ mapping hàng hóa              shopee       ${False}
    ${resp}    run keyword and ignore error     Tìm kiếm hàng hóa phân loại trên KV qua Api    ${search_key}
    ${product_code_list}     get value from json      ${resp.json()}     $..Data..Code
    FOR    ${i}    IN    @{product_code_list}
        run keyword and ignore error     Delete product thr API    ${i}
    END

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    shopee
    ${channel_id}    ${identitykey_id}  Get shopee channel id and identitykey id thr API    ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Tạo đơn đặt hàng trên sàn shopee
    [Arguments]    ${input_shop_shopee}     ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}
    ${info}    create order Shopee     ${input_shop_shopee}  ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}
    ${get_ma_dh_shopee}     get from dictionary    ${info}     ma_dh_shopee
    ${item_id}              get from dictionary    ${info}     item_id
    ${ma_dh_kv}   Catenate    DHSPE_${get_ma_dh_shopee}
    ${ma_hd}      catenate    HDSPE_${get_ma_dh_shopee}
    set test variable   ${ma_dh}        ${get_ma_dh_shopee}
    set test variable   ${ma_dh_kv}     ${ma_dh_kv}
    set test variable   ${ma_hd}        ${ma_hd}
    set test variable   ${get_item_id}  ${item_id}
    log to console     Check mã đơn hàng ${ma_dh}
    Tạo thông tin giao hàng                                         ${shopee_shop}     ${ma_dh}
    Call shopee webhook create order                                ${ma_dh}           READY_TO_SHIP

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Tạo list biến đầu vào cho đơn hàng
    [Documentation]     Key này sẽ tạo cho ta 1 list gồm các giá trị truyền vào: ví dụ list1 = {1, 4, 8, d, f} để tạo biến cho toàn TC
    [Arguments]     ${ten_list}    @{gia_tri}
    ${list1}     create list     @{gia_tri}
    set test variable    ${${ten_list}}     ${list1}

Kiểm tra và xóa hàng hóa KV trước khi tạo đơn
    [Arguments]    ${shopee_shop}    @{list_sku_sp_san}
    FOR    ${i}     IN     @{list_sku_sp_san}
        Lấy thông tin cấu hình thiết lập                    shopee
        Tùy chỉnh đồng bộ mapping hàng hóa                  shopee     auto_mapping_product=${False}
        run keyword and ignore error    delete product thr api         ${i}
        ${resp}      API GET thông tin hàng hóa trên sàn Shopee        ${shopee_shop}     ${i}
        ${check}    run keyword and return status      should contain               ${resp.text}         KvProductSku":""
        run keyword if    '${check}'=='False'     xóa mapping hh shopee bằng sản phẩm trên sàn     ${shopee_shop}  ${list_sku_sp_san}[${i}]
    END

Lấy thông tin hàng hóa trên Shopee
    [Arguments]      ${shopee_shop}    ${sku_hh_san}
    ${resp}         API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${sku_hh_san}
    ${ten_hh_san}   get value from json     ${resp.json()}     $.Data..ItemName
    set test variable     ${ten_hh_san}     ${ten_hh_san}[0]
    ${gia_hh_san}   get value from json     ${resp.json()}     $.Data..Price
    set test variable     ${gia_hh_san}     ${gia_hh_san}[0]
    ${ton_hh_san}   get value from json     ${resp.json()}     $.Data..OnHand
    set test variable     ${ton_hh_san}     ${ton_hh_san}[0]
    ${item_id_hh_san}      get value from json     ${resp.json()}     $.Data..ItemId
    set test variable     ${item_id_hh_san}        ${item_id_hh_san}[0]

Kiểm tra thông tin hàng tạo tự động đúng thông tin với hàng trên shopee
    [Arguments]      ${shopee_shop}    ${sku_hh_san}     ${ma_hh_kv}     ${branch_name}=default
    Lấy thông tin hàng hóa trên Shopee         ${shopee_shop}       ${sku_hh_san}
    ${resp}    Get product kv Info thr API     ${ma_hh_kv}          ${branch_name}
    ${ten_hang_kv}    get value from json      ${resp.json()}       $..Data[?(@.Code=="${ma_hh_kv}")].FullName
    ${ten_hang_kv}    set variable if          ${ten_hang_kv}       ${ten_hang_kv}[0]    0
    should be equal as strings                 ${ten_hang_kv}       ${ten_hh_san}
    ${ton_kho_kv}     get value from json      ${resp.json()}       $..Data[?(@.Code=="${ma_hh_kv}")].OnHand
    ${ton_kho_kv}     set variable if          ${ton_kho_kv}        ${ton_kho_kv}[0]     0
    should be equal as strings                 ${ton_kho_kv}        ${ton_hh_san}
    ${gia_sp_kv}      get value from json      ${resp.json()}       $..Data[?(@.Code=="${ma_hh_kv}")].BasePrice
    ${gia_sp_kv}      set variable if          ${gia_sp_kv}         ${gia_sp_kv}[0]     0
    should be equal as strings                 ${gia_sp_kv}         ${gia_hh_san}

Kiểm tra và xóa mapping hàng hóa
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH shopee bằng sản phẩm trên sàn     ${shopee_shop}    ${sku_sp_san}

Kiểm tra đơn hàng trong danh sách lỗi
    [Arguments]    ${ma_dh_kv}     @{check_msg}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách đơn lỗi    ${ma_dh_kv}       @{check_msg}

Kiểm tra danh sách đơn lỗi
    [Arguments]     ${ma_dh_kv}     @{check_msg}
    ${response}          Lấy danh sách đơn hàng lỗi
    should contain       ${response.text}           ${ma_dh_kv}
    should contain       ${response.text}           @{check_msg}



