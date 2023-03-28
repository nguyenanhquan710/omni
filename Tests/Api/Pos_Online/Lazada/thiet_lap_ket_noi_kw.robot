*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/Pos_Online/api_lazada.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/api_lazada.robot
Resource           ../../../../Api/api_dathang.robot
Resource           ../../../../Api/api_nha_cung_cap.robot
Resource           ../../../../Api/api_phieu_nhap_hang.robot
Library            DateTime

*** Keywords ***
Kiểm tra danh sách hàng hóa lỗi
    [Arguments]     ${shop_name}
    ${resp1}    Lấy tất cả danh sách hàng hóa lỗi sàn Lazada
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

Kiểm tra bộ lọc hàng hóa Tất cả
    ${resp1}    Lọc hàng hóa theo trạng thái sàn lazada     ${lazada_shop}    all
    should contain regexp matches in string     ${resp1.text}     "KvProductId":0        KvProductSku":"\\w+"    KvProductSku":""

Kiểm tra bộ lọc hàng hóa Đã liên kết
    ${resp1}    Lọc hàng hóa theo trạng thái sàn lazada     ${lazada_shop}    true
    should not contain regexp matches in string     ${resp1.text}    KvProductSku":""     "KvProductId":0

Kiểm tra bộ lọc hàng hóa Chưa liên kết
    ${resp1}    Lọc hàng hóa theo trạng thái sàn lazada    ${lazada_shop}    false
    should not contain regexp matches in string     ${resp1.text}     KvProductSku":"\\w+"

Nhập hàng cho sản phẩm KV
    [Arguments]     ${ma_hh_kv}    ${ten_nha_cc}    ${so_luong_nhap}
    ${ton_kv_1}    lấy thông tin tồn kho hh kv qua api     ${ma_hh_kv}
    ${resp}    Tạo phiếu nhập hàng cho hàng hóa thường        ${ma_hh_kv}    ${ten_nha_cc}    ${so_luong_nhap}
    ${ton_kv_2}     lấy thông tin tồn kho hh kv qua api     ${ma_hh_kv}
    ${check}    evaluate    ${ton_kv_2}-${ton_kv_1}
    should be equal as numbers     ${check}     ${so_luong_nhap}
    set test variable      ${ma_phieu_nhap}     ${resp.json()['CompareCode']}

Chờ đến khi hóa đơn ra khỏi danh sách lỗi
    [Arguments]     ${ma_dh}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra hóa đơn không nằm trong danh sách lỗi     ${ma_dh}

Kiểm tra hóa đơn không nằm trong danh sách lỗi
    [Arguments]     ${ma_dh}
    ${stt}    ${resp}    run keyword and ignore error     Tìm kiếm hóa đơn trên danh sách đồng bộ lỗi           ${ma_dh}
    should be equal as strings     ${stt}    FAIL
    should not contain    ${resp}     '"Code":"${ma_dh_kv}"'

Kiểm tra danh sách hóa đơn lỗi
    [Arguments]        ${ma_dh}    @{check_msg}
    ${res}          Chờ đến khi hóa đơn xuất hiện trên danh sách lỗi          ${ma_dh}
    ${res}          Tìm kiếm hóa đơn trên danh sách đồng bộ lỗi                 ${ma_dh}
    should contains                     ${res.text}    @{check_msg}

Chuyển trạng thái đơn hàng
    [Arguments]    ${list_sku}    ${list_price}    ${status}
    Update status order Lazada    ${ma_dh}      ${list_sku}    ${list_price}     ${ten_kh}   ${dien_thoai}    ${dia_chi}    ${phuong_xa}   ${status}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Chờ đến khi đơn hàng không nằm trong danh sách lỗi
    [Arguments]    ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng không nằm trong danh sách lỗi   ${ma_dh_kv}

Kiểm tra đơn hàng không nằm trong danh sách lỗi
    [Arguments]     ${ma_dh}
    ${stt}    ${resp}    run keyword and ignore error     Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi     ${ma_dh}
    should be equal as strings     ${stt}    FAIL
    should not contain  ${resp}      '"Code":"DHLZD_${ma_dh}"'

Kiểm tra danh sách đơn hàng lỗi
    [Arguments]      ${ma_dh}    @{check_msg}
    ${res}        Chờ đến khi đơn hàng xuất hiện trên danh sách lỗi             ${ma_dh}
    ${res}    Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi          ${ma_dh}
    should contains      ${res.text}    @{check_msg}

Tạo đơn đặt hàng sàn Lazada
    [Arguments]    ${list_sku_san_pham}    ${oder_status}
    ${info}     Tạo đơn đặt hàng Lazada qua API     ${list_sku_san_pham}    ${oder_status}
    ${order_number}     get from dictionary    ${info}     ma_dh_lazada
    ${get_oder_id}    Get order id by order number thr API    ${order_number}
    ${ma_dh_kv}   Set Variable    DHLZD_${get_oder_id}
    ${ma_hoa_don_kv}   Set Variable    HDLZD_${get_oder_id}.1
    set test variable    ${ma_dh_kv}     ${ma_dh_kv}
    set test variable    ${ma_dh}         ${get_oder_id}
    log to console       check mã đơn hàng ${ma_dh_kv}
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    set test variable    ${dien_thoai}   ${dien_thoai}
    set test variable    ${dia_chi}      ${dia_chi}
    set test variable    ${phuong_xa}    ${phuong_xa}
    set test variable    ${ma_hd_kv}     ${ma_hoa_don_kv}
    set test variable    ${ten_kh}       ${ten_kh}

Lấy thông tin hàng hóa sàn Lazada
    [Arguments]    ${sku_hh}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada     ${lazada_shop}    ${sku_hh}
    set test variable     ${ten_hh_san}     ${resp.json()['Data'][0]['ItemName']}
    set test variable     ${item_id}     ${resp.json()['Data'][0]['ItemId']}

Hủy kết nối giữa hh sàn lazada và Kv nếu có
    [Arguments]     ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada     ${lazada_shop}      ${sku_hh_san}
    ${check}    run keyword and return status     should contain     ${resp.text}    "KvProductSku":""
    run keyword if     '${check}'=='False'    Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${sku_hh_san}

Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}    Get lazada channel id thr API     ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}

Xóa hàng hóa đã liên kết trên kv
    ${response}     Lấy thông tin hàng hóa trên danh sách đã liên kết          200     ${channel_id}
    ${kvProductId}    get value from json      ${response.json()}    $..KvProductId
    log    ${kvProductId}
    FOR    ${id}    IN     @{kvProductId}
        run keyword and ignore error    Delete product by product id thr API      ${id}
    END