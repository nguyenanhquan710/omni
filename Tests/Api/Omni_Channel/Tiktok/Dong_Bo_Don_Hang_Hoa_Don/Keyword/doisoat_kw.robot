*** Settings ***
Resource    ../../../../../../Web/KiotViet/Thiet_Lap/quan_ly_nguoi_dung.robot
Resource    ../../../../../../Api/api_tiktok.robot
Resource    ../../../../../../Api/api_quan_ly_don_tu_san.robot
*** Variables ***
*** Keywords ***
Xóa mapping hàng hóa tiktok
    [Arguments]    ${tiktok_shop}       ${sku_hh_san}
    run keyword and ignore error    Xóa mapping hàng hóa trên sàn tiktok    ${tiktok_shop}       ${sku_hh_san}

Kiểm tra người dùng có quyền thanh toán hóa đơn
    [Arguments]     ${ten_nguoi_dung}    ${password}
    ${resp}    Lấy thông tin tại màn hình đối soát theo tên người dùng     ${ten_nguoi_dung}    ${password}
    should contains    ${resp.text}     "Payment_Create":true     "Payment_Update":true     "PurchasePayment_Create":true     "PurchasePayment_Delete":true
    ...    "PurchasePayment_Update":true    "Payment_Delete":true

Kiểm tra người dùng không có quyền thanh toán hóa đơn
    [Arguments]     ${ten_nguoi_dung}    ${password}
    ${resp}    Lấy thông tin tại màn hình đối soát theo tên người dùng     ${ten_nguoi_dung}    ${password}
    should not contains    ${resp.text}     "Payment_Create":true     "Payment_Update":true     "PurchasePayment_Create":true     "PurchasePayment_Delete":true
    ...    "PurchasePayment_Update":true    "Payment_Delete":true

Kiểm tra đơn hàng chưa thanh toán tại màn hình đối soát
    [Arguments]     ${ma_dh_kv}    @{check_msg}
    wait until keyword succeeds    ${retry}x    ${retry_interval}     Tìm kiếm hóa đơn với trạng thái chênh lệch chưa thanh toán    ${ma_dh_kv}
    ${resp}    Tìm kiếm hóa đơn với trạng thái chênh lệch chưa thanh toán    ${ma_dh_kv}
    should contains     ${resp.text}    @{check_msg}

Kiểm tra đơn hàng đã thanh toán tại màn hình đối soát
    [Arguments]     ${ma_dh_kv}    @{check_msg}
    wait until keyword succeeds    ${retry}x    ${retry_interval}   Tìm kiếm hóa đơn với trạng thái chênh lệch đã thanh toán    ${ma_dh_kv}
    ${resp}    Tìm kiếm hóa đơn với trạng thái chênh lệch đã thanh toán    ${ma_dh_kv}
    should contains     ${resp.text}    @{check_msg}

Tạo đơn đặt hàng tiktok với trạng sàn chưa thanh toán
    [Arguments]     ${input_tiktok}    ${list_sku_san_pham}
    ${get_order_id}      tạo đơn đặt hàng tiktok cho testcase đối soát       ${input_tiktok}    ${list_sku_san_pham}
    Call webhook tiktok                                         ${get_order_id}         ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${order_id}          ${get_order_id}
    set test variable   ${ma_dh_kv}          ${ma_dh_kv}
    set test variable   ${ma_hd_kv}          ${ma_hd_kv}

Kiểm tra trạng và thông tin hóa đơn
    [Arguments]     ${ma_dh_kv}      ${trang_thai}    @{check_msg}
    ${retry_1}    evaluate     ${retry}-1
    FOR    ${i}    IN RANGE     ${retry}
        Kiểm tra trạng thái giao trong thông tin giao hàng    ${ma_dh_kv}    ${trang_thai}
        ${resp}     Lấy thông tin hóa đơn     ${ma_dh_kv}
        ${check}    run keyword and return status      should contains    ${resp.text}    @{check_msg}
        exit for loop if    ${check}
        run keyword if    '${check}'=='False'    sleep     ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL      thông tin check không đúng
    END

Kiểm tra người dùng đã được tạo
    [Arguments]    ${ten_nguoi_dung}    ${ten_dang_nhap}    ${branch_name}=default
    ${check}    get user id by username     ${ten_nguoi_dung}
    ${sdt}   generate random string    7    [NUMBERS]
    run keyword if     '${check}'=='0'    Tạo mới người dùng    ${ten_nguoi_dung}        ${ten_dang_nhap}              123         098${sdt}       Nhân viên thu ngân    branch_name=${branch_name}

Chia quyền thanh toán hóa đơn cho người dùng
    [Arguments]     ${ten_nguoi_dung}    ${thanh_toan_hoa_don_stt}
    ${dict}    create dictionary     Payment_Create=${thanh_toan_hoa_don_stt}    Payment_Delete=${thanh_toan_hoa_don_stt}               Payment_Update=${thanh_toan_hoa_don_stt}
     ...   PurchasePayment_Create=${thanh_toan_hoa_don_stt}                      PurchasePayment_Delete=${thanh_toan_hoa_don_stt}       PurchasePayment_Update=${thanh_toan_hoa_don_stt}
    Phân quyền cho người dùng     ${ten_nguoi_dung}      ${dict}

Kiểm tra đơn hàng tại màn hình đối soát
    [Arguments]    ${ma_hd_kv}    @{check_msg}
    ${retry_1}    evaluate     ${retry}-1
    FOR    ${i}    IN RANGE     ${retry}
        ${resp}    Lấy thông tin đơn hàng tại màn hình đối soát    ${ma_hd_kv}
        ${check}    run keyword and return status      should contains    ${resp.text}    @{check_msg}
        exit for loop if    ${check}
        run keyword if    '${check}'=='False'    sleep     ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL      thông tin check không đúng
    END

Kiểm tra đơn hàng không ở màn hình đối soát
    [Arguments]    ${ma_hd_kv}
    ${retry_1}    evaluate     ${retry}-1
    FOR    ${i}    IN RANGE     ${retry}
        ${stt}    ${resp}    run keyword and ignore error    Lấy thông tin đơn hàng tại màn hình đối soát    ${ma_hd_kv}
        ${check}    run keyword and return status    should be equal as strings    ${stt}     FAIL
        exit for loop if    ${check}
        run keyword if    '${check}'=='False'    sleep     ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL      Đơn ${ma_hd_kv} vẫn nằm trong màn hình đối soát
    END

Chờ đến khi hóa đơn tạo thành công
    [Arguments]     ${ma_hd_kv}
    wait until keyword succeeds    ${retry}x    ${retry_interval}     Get invoice id       ${ma_hd_kv}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]     ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Lấy thông tin hàng hóa sàn Tiktok
    [Arguments]    ${sku_hh}
    ${resp}    api get thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_hh}
    set test variable     ${ten_hh_san}     ${resp.json()['Data'][0]['ItemName']}
    set test variable     ${item_id}     ${resp.json()['Data'][0]['ItemId']}

Tạo order settlements cho đơn tiktok đã tạo
    [Arguments]    ${order_id}      ${tiktok_shop}       ${payment_fee}=5000    ${flat_fee}=5000    ${settlement_amount}=2000
    Tạo order settlements cho đơn tiktok                ${order_id}      ${tiktok_shop}     payment_fee=${payment_fee}    platform_commission=0    flat_fee=${flat_fee}   sales_fee=0
    ...    affiliate_commission=0  vat=0    shipping_fee_adjustment=0   shipping_fee=0     settlement_amount=${settlement_amount}
    set test variable   ${settlement_amount}            ${settlement_amount}

Tạo đơn đặt hàng tiktok
    [Arguments]           ${input_tiktok}    ${list_sku_san_pham}    ${payment_fee}    ${flat_fee}    ${settlement_amount}=0
    ${get_order_id}      tạo đơn đặt hàng tiktok cho testcase đối soát       ${input_tiktok}    ${list_sku_san_pham}
    Tạo order settlements cho đơn tiktok đã tạo     ${get_order_id}          ${tiktok_shop}     payment_fee=${payment_fee}    flat_fee=${flat_fee}     settlement_amount=${settlement_amount}
    Call webhook tiktok                                         ${get_order_id}         ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${order_id}          ${get_order_id}
    set test variable   ${ma_dh_kv}          ${ma_dh_kv}
    set test variable   ${ma_hd_kv}          ${ma_hd_kv}