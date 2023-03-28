*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/Pos_Online/api_shopee.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/api_shopee.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/api_dathang.robot
Resource           ../../../../Api/api_nha_cung_cap.robot
Resource           ../../../../Api/api_phieu_nhap_hang.robot
Library            DateTime

*** Keywords ***
Kiểm tra đơn hàng không đồng bộ về tab Đã xử lý
    [Arguments]    ${order_sn}
    sleep      1m
    Kiểm tra đơn hàng không nằm trong DS Đã xử lý - wait success    ${order_sn}

Kiểm tra danh sách hàng hóa lỗi
    [Arguments]     ${shopee_name}
    ${resp1}    Lấy tất cả danh sách hàng hóa lỗi sàn shopee
    ${resp2}    Lấy danh sách đồng bộ hàng hóa lỗi tại liên kết hàng hóa theo tên shop
    ${total}    get value from json     ${resp2.json()}      $..Total    # Số lượng hàng hóa lỗi
    ${check}    run keyword and return status     should not be equal      ${total}     0
    ### lấy thông tin
    run keyword if     '${check}'=='True'    Kiểm tra thông tin hàng hóa lỗi    ${total}     ${resp1}    ${resp2}

Kiểm tra thông tin hàng hóa lỗi
    [Arguments]     ${total}    ${resp1}    ${resp2}
    ${ten_hh_loi}    get value from json     ${resp2.json()}      $..Data..ItemName
    ${message_loi}    get value from json     ${resp2.json()}     $..Data..ErrorMessage
    FOR     ${i}    IN RANGE     ${total}[0]
        Should contains      ${resp1.json()['Data'][0]['ChannelProducts']}    ${ten_hh_loi[${i}]}
        Should contains      ${resp1.json()['Data'][0]['ChannelProducts']}    ${message_loi[${i}]}
    END

Nhập hàng cho sản phẩm KV
    [Arguments]     ${ma_hh_kv}    ${ten_nha_cc}    ${so_luong_nhap}
    ${ton_kv_1}    lấy thông tin tồn kho hh kv qua api     ${ma_hh_kv}
    ${resp}    Tạo phiếu nhập hàng cho hàng hóa thường        ${ma_hh_kv}    ${ten_nha_cc}    ${so_luong_nhap}
    ${ton_kv_2}     lấy thông tin tồn kho hh kv qua api     ${ma_hh_kv}
    ${check}    evaluate    ${ton_kv_2}-${ton_kv_1}
    should be equal as numbers     ${check}     ${so_luong_nhap}
    set test variable      ${ma_phieu_nhap}     ${resp.json()['CompareCode']}

Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API
    [Arguments]     ${sku_sp}      ${gia_moi}
    ${retry}    evaluate    ${retry}+1
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá theo thiết lập giá       ${sku_sp}      ${gia_moi}

Kiểm tra đồng bộ giá theo thiết lập giá
    [Arguments]     ${sku_sp}      ${gia_moi}
    Lấy thông tin hàng hóa sàn shopee     ${sku_sp}
    ${response}     Get item information via shopee api     ${item_id}
    ${shopee_price}    set variable      ${response.json()['response']['item_list'][0]['price_info'][0]['current_price']}
    should be equal as numbers     ${shopee_price}     ${gia_moi}

Kiểm tra đồng bộ tồn kho trên Shopee thông qua API
    [Arguments]     ${sku_sp}    ${ton}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Shopee    ${sku_sp}    ${ton}

Kiểm tra đồng bộ tồn kho trên Shopee
    [Arguments]     ${sku_sp}    ${ton}
    Lấy thông tin hàng hóa sàn shopee     ${sku_sp}
    ${response}     Get item information via shopee api     ${item_id}
    ${shopee_stock}    set variable     ${response.json()['response']['item_list'][0]['stock_info_v2']['summary_info']['total_available_stock']}
    should be equal as numbers    ${shopee_stock}   ${ton}

Kiểm tra hàng hóa đã mapping đúng sản phẩm qua item id
    [Documentation]     Dành cho mapping hh 1- N
    [Arguments]      ${item_id}     ${ma_hh_kv}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${item_id}
    ${check_1}    run keyword and return status     should contain     ${resp.text}    "KvProductSku":"${ma_hh_kv}"
    run keyword if    '${check_1}'=='False'     run keyword and ignore error      Hủy kết nối giữa hh sàn Shopee và Kv nếu có      ${shopee_shop}    ${item_id}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${item_id}
    ${check_2}    run keyword and return status     should contain     ${resp.text}    "KvProductSku":""
    run keyword if    '${check_2}'=='True'    Liên kết hàng hóa sàn và Kv pos bằng item id     ${shopee_shop}      ${item_id}     ${ma_hh_kv}

Thay đổi tồn cho sản phẩm KV
    [Arguments]    ${ma_hh_kv}
    ${ton_kho}     generate random string      3     123456789
    update product thr api                                  pro     ${ma_hh_kv}    none     none      ${ton_kho}
    set test variable     ${ton_kho}       ${ton_kho}

Thay đổi giá cho sản phẩm KV
    [Arguments]    ${ma_hh_kv}
    ${gia_ban}     generate random string      2     456789
    update product thr api                                  pro     ${ma_hh_kv}    none     ${gia_ban}      none
    set test variable     ${gia_ban}       ${gia_ban}000

Lấy thông tin tồn kho hh KV
     [Arguments]     ${ma_hh_kv}      ${branch_name}=default
     ${ton_kho}            Lấy thông tin tồn kho hh KV qua API       ${ma_hh_kv}    branch_name=${branch_name}
     set test variable     ${ton_kho}       ${ton_kho}

Kiểm tra Không bộ Tồn trên Shopee với liên kết 1 vs N khi mapping trùng SKU
    [Arguments]      ${ma_sku_shopee}
    ${check}    run keyword and return status     Kiểm tra đồng bộ Tồn trên Shopee với liên kết 1 vs N khi mapping trùng SKU      ${ma_sku_shopee}
    should be equal as strings     ${check}     False

Kiểm tra đồng bộ Tồn trên Shopee với liên kết 1 vs N khi mapping trùng SKU
    [Arguments]      ${ma_sku_shopee}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${ma_sku_shopee}
    @{item_id}    get value from json     ${resp.json()}    $.Data..ItemId
    ${fail_retry}   evaluate    ${retry}-1
    FOR    ${item}    IN     @{item_id}
        FOR    ${i}    IN RANGE     ${retry}
            ${response}     Get item information via shopee api     ${item}
            ${shopee_stock}    set variable     ${response.json()['response']['item_list'][0]['stock_info_v2']['summary_info']['total_available_stock']}
            ${check}    run keyword and return status     list should contain value    ${sl_ton}    ${shopee_stock}
            run keyword if    '${check}'=='False'    sleep       ${retry_interval}
            exit for loop if     ${check}
            run keyword if     '${i}'=='${fail_retry}'    fail    chưa đồng bộ tồn "${sl_ton} not contain ${shopee_stock}"
        END
    END

Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn
    [Arguments]     ${tong_ton}
    ${ton_2}    evaluate    ${tong_ton}//2
    ${ton_1}    evaluate     ${tong_ton}-${ton_2}
    @{sl_ton}    create list     ${ton_1}    ${ton_2}
    set test variable    @{sl_ton}    @{sl_ton}

Kiểm tra danh sách hóa đơn lỗi
    [Arguments]        ${ma_dh}    @{check_msg}
    ${res}          Chờ đến khi hóa đơn xuất hiện trên danh sách lỗi          ${ma_dh}
    ${res}          Tìm kiếm hóa đơn trên danh sách đồng bộ lỗi                 ${ma_dh}
    should contains                     ${res.text}    @{check_msg}

Kiểm tra bộ lọc hàng hóa Tất cả
    ${resp1}    Lọc hàng hóa theo trạng thái sàn shopee     ${shopee_shop}    all
    should contain regexp matches in string     ${resp1.text}     "KvProductId":0        KvProductSku":"\\w+"    KvProductSku":""

Kiểm tra bộ lọc hàng hóa Đã liên kết
    ${resp1}    Lọc hàng hóa theo trạng thái sàn shopee     ${shopee_shop}    true
    should not contain regexp matches in string     ${resp1.text}    KvProductSku":""     "KvProductId":0

Kiểm tra bộ lọc hàng hóa Chưa liên kết
    ${resp1}    Lọc hàng hóa theo trạng thái sàn shopee    ${shopee_shop}    false
    should not contain regexp matches in string     ${resp1.text}     KvProductSku":"\\w+"

Chờ đến khi đơn hàng ra khỏi danh sách lỗi
    [Arguments]     ${ma_dh}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra đơn hàng không nằm trong danh sách lỗi    ${ma_dh}

Chờ đến khi hóa đơn ra khỏi danh sách lỗi
    [Arguments]     ${ma_dh}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra hóa đơn không nằm trong danh sách lỗi     ${ma_dh}

Kiểm tra hóa đơn không nằm trong danh sách lỗi
    [Arguments]     ${ma_dh}
    ${stt}    ${resp}    run keyword and ignore error     Tìm kiếm hóa đơn trên danh sách đồng bộ lỗi           ${ma_dh}
    should be equal as strings     ${stt}    FAIL
    should not contain      ${resp}     "Code":"HDSPE_${ma_dh}"

Kiểm tra đơn hàng không nằm trong danh sách lỗi
    [Arguments]     ${ma_dh}
    ${stt}    ${resp}    run keyword and ignore error     Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi          ${ma_dh}
    should be equal as strings     ${stt}    FAIL
    should not contain      ${resp}     "Code":"DHSPE_${ma_dh}"

Lấy thông tin hàng hóa sàn shopee
    [Arguments]    ${sku_hh}
    ${resp}    Lấy thông tin hàng hóa sàn shopee tại KV      ${shopee_shop}    ${sku_hh}
    set test variable     ${ten_hh_san}     ${resp.json()['Data'][0]['ItemName']}
    set test variable     ${item_id}     ${resp.json()['Data'][0]['ItemId']}

Kiểm tra danh sách đơn hàng lỗi
    [Arguments]      ${ma_dh}    @{check_msg}
    ${res}        Chờ đến khi đơn hàng xuất hiện trên danh sách lỗi              ${ma_dh}
    ${res}    Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi         ${ma_dh}
    should contains      ${res.text}    @{check_msg}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    shopee
    ${channel_id}   ${identity_id}    Get shopee channel id and identitykey id thr API      ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos
    [Arguments]       ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${info}     Tạo đơn hàng sàn Shopee Pos Online      ${shopee_shop}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    123456
    ${order_sn}     get from dictionary                 ${info}     ma_dh_shopee
    set test variable                                   ${ma_dh}         ${order_sn}
    log to console      ${order_sn}

Update trạng thái hóa đơn
    [Arguments]      ${ma_dh}    ${status}
    Update order status thr API                                     ${shopee_shop}   ${ma_dh}    ${status}
    Call shopee webhook create order                                ${ma_dh}           ${status}

Tạo đơn đặt hàng trên sàn shopee
    [Arguments]        ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     ${order_Status}
    ${info}    create order Shopee     ${shopee_shop}  ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}
    ${get_ma_dh_shopee}     get from dictionary    ${info}     ma_dh_shopee
    ${item_id}              get from dictionary    ${info}     item_id
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${ma_dh_kv}   Catenate    DHSPE_${get_ma_dh_shopee}
    ${ma_kh}      Catenate    KHSPE${get_ma_dh_shopee} - ${ten_kh}
    ${ma_hd}      catenate    HDSPE_${get_ma_dh_shopee}
    set test variable   ${ma_dh}        ${get_ma_dh_shopee}
    set test variable   ${ma_dh_kv}     ${ma_dh_kv}
    set test variable   ${ma_hd}        ${ma_hd}
    set test variable   ${get_item_id}  ${item_id}
    set test variable   ${ma_kh}        ${ma_kh}
    set test variable   ${ten_kh}       ${ten_kh}
    set test variable   ${dien_thoai}   ${dien_thoai}
    set test variable   ${dia_chi}      ${dia_chi}
    set test variable   ${phuong_xa}    ${phuong_xa}
    log to console     Check mã đơn hàng ${ma_dh}
    Cập nhật trạng thái đơn hàng                                    ${ma_dh}     ${order_Status}
    Tạo thông tin giao hàng                                         ${shopee_shop}     ${ma_dh}
    Call shopee webhook create order                                ${ma_dh}           READY_TO_SHIP

Kiểm tra đơn hàng trong DS đã xử lý
    [Arguments]     ${order_sn}
    wait until keyword succeeds     ${retry}x    ${retry_interval}   Tìm đơn đặt hàng theo tab       ${order_sn}        processed

Tạo đơn đặt hàng trên sàn shopee để tạo hóa đơn lỗi
    [Arguments]        ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}
    ${info}    create order Shopee     ${shopee_shop}  ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}
    ${get_ma_dh_shopee}     get from dictionary    ${info}     ma_dh_shopee
    set test variable   ${ma_dh}        ${get_ma_dh_shopee}
    log to console     Check mã đơn hàng ${ma_dh}
    Tạo thông tin giao hàng                                         ${shopee_shop}     ${ma_dh}
#    Cập nhật trạng thái đơn hàng                                    ${ma_dh}     READY_TO_SHIP
    Call shopee webhook create order                                ${ma_dh}           READY_TO_SHIP

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${retry}    evaluate    ${retry}+1
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Xóa hàng hóa đã liên kết trên kv
    ${response}     Lấy thông tin hàng hóa trên danh sách đã liên kết          200     ${channel_id}
    ${kvProductId}    get value from json      ${response.json()}    $..KvProductId
    log    ${kvProductId}
    FOR    ${id}    IN     @{kvProductId}
        run keyword and ignore error    Delete product by product id thr API      ${id}
    END