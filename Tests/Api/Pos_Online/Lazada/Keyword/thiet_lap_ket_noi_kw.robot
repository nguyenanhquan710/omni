*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Api/Pos_Online/api_lazada.robot
Resource           ../../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../../Api/api_lazada.robot
Resource           ../../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../../Api/api_dathang.robot
Resource           ../../../../../Api/api_nha_cung_cap.robot
Resource           ../../../../../Api/api_phieu_nhap_hang.robot
Library            DateTime

*** Keywords ***
Kiểm tra đơn hàng không nằm trong danh sách lỗi
    [Arguments]     ${ma_dh}
    ${stt}    ${resp}    run keyword and ignore error     Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi     ${lazada_Shop}      ${ma_dh}
    should be equal as strings     ${stt}    FAIL
    should contain      ${resp}    does not contain '"Code":"DHLZD_${ma_dh}"'

Chờ đến khi đơn hàng ra khỏi danh sách lỗi
    [Arguments]     ${ma_dh}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra đơn hàng không nằm trong danh sách lỗi    ${ma_dh}

Kiểm tra danh sách đơn hàng lỗi
    [Arguments]      ${ma_dh}    @{check_msg}
    ${res}        Chờ đến khi đơn hàng xuất hiện trên danh sách lỗi        ${lazada_shop}      ${ma_dh}
    ${res}    Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi     ${lazada_shop}      ${ma_dh}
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

Lấy thông tin hàng hóa sàn Lazada
    [Arguments]    ${sku_hh}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada     ${lazada_shop}    ${sku_hh}
    set test variable     ${ten_hh_san}     ${resp.json()['Data'][0]['ItemName']}
    set test variable     ${item_id}     ${resp.json()['Data'][0]['ItemId']}

Hủy kết nối giữa hh sàn và Kv nếu có
    [Arguments]     ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada     ${lazada_shop}      ${sku_hh_san}
    ${check}    run keyword and return status     should contain     ${resp.text}    "KvProductSku":""
    run keyword if     '${check}'=='False'    Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${sku_hh_san}

Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}    Get lazada channel id thr API     ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}
