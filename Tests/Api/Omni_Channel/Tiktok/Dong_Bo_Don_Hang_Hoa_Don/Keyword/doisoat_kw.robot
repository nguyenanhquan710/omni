*** Settings ***
Resource    ../../../../../../Web/KiotViet/Thiet_Lap/quan_ly_nguoi_dung.robot
Resource    ../../../../../../Api/api_tiktok.robot
Resource    ../../../../../../Api/api_quan_ly_don_tu_san.robot
*** Variables ***
*** Keywords ***
Kiểm tra trạng và thông tin hóa đơn
    [Arguments]     ${ma_dh_kv}      ${trang_thai}    @{check_msg}
    Kiểm tra trạng thái giao trong thông tin giao hàng    ${ma_dh_kv}    ${trang_thai}
    ${resp}     Lấy thông tin hóa đơn     ${ma_dh_kv}
    should contains     ${resp.text}     @{check_msg}

Kiểm tra người dùng đã được tạo
    [Arguments]    ${ten_nguoi_dung}    ${ten_dang_nhap}    ${branch_name}=default
    ${check}    get user id by username     ${ten_nguoi_dung}
    ${sdt}   generate random string    7    [NUMBERS]
    run keyword if     '${check}'=='0'    Tạo mới người dùng    ${ten_nguoi_dung}        ${ten_dang_nhap}              123         098${sdt}       Nhân viên thu ngân    branch_name=${branch_name}

Chia quyền thanh toán hóa đơn cho người dùng
    [Arguments]     ${ten_nguoi_dung}    ${thanh_toan_hoa_don_stt}
    ${dict}    create dictionary     Payment_Create=${thanh_toan_hoa_don_stt}    Payment_Delete=${thanh_toan_hoa_don_stt}               Payment_Update=${thanh_toan_hoa_don_stt}
     ...   PurchasePayment_Create=${thanh_toan_hoa_don_stt}                      PurchasePayment_Delete=${thanh_toan_hoa_don_stt}       PurchasePayment_Update=${thanh_toan_hoa_don_stt}
    Phân quyền cho người dùng     trang1      ${dict}

Kiểm tra đơn hàng tại màn hình đối soát
    [Arguments]    ${ma_hd_kv}    @{check_msg}
    ${resp}    Lấy thông tin đơn hàng tại màn hình đối soát    ${ma_hd_kv}
    should contains    ${resp}    @{check_msg}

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
    ${get_order_id}      tạo đơn đặt hàng tiktok qua api 2       ${input_tiktok}    ${list_sku_san_pham}
    Tạo order settlements cho đơn tiktok đã tạo     ${get_order_id}          ${tiktok_shop}     payment_fee=${payment_fee}    flat_fee=${flat_fee}     settlement_amount=${settlement_amount}
    Call webhook tiktok                                         ${get_order_id}         ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${order_id}          ${get_order_id}
    set test variable   ${ma_dh_kv}          ${ma_dh_kv}
    set test variable   ${ma_hd_kv}          ${ma_hd_kv}

Tạo đơn đặt hàng tiktok qua API 2
    [Arguments]     ${input_tiktok}    ${list_sku_san_pham}    ${payment_method}=CASH_ON_DELIVERY  ${order_status}=111     ${sub_total}=default   ${platform_discount}=0   ${shipping_fee_seller_discount}=0
    ${rand_str}     generate random string      10
    ${rand_num}     generate random string      8     [NUMBERS]
    ${ten_kh}       catenate        AUTO_NAME_${rand_str}
    ${dia_chi}      catenate        AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate        AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate        AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate        AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate        03${rand_num}
    ${length}       get length      ${list_sku_san_pham}
    ${data_item}        Create List
    FOR     ${index}    IN RANGE    ${length}
            ${resp}     api get thông tin hàng hóa trên sàn tiktok      ${input_tiktok}    ${list_sku_san_pham}[${index}]
            ${product_name}     set variable    ${resp.json()['Data'][0]['ItemName']}
            ${price}     set variable    ${resp.json()['Data'][0]['Price']}
            ${get_item_id}     set variable     ${resp.json()['Data'][0]['ItemId']}
            ${get_parent_item_id}     set variable     ${resp.json()['Data'][0]['ParentItemId']}
            ${get_map_id}     set variable     ${resp.json()['Data'][0]['Id']}
            append to list    ${data_item}    { "product_id": "${get_parent_item_id}", "product_name": "${product_name}", "quantity": 1, "seller_sku": "", "sku_display_status": ${order_status}, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/27c0818bb43940e5b4a07f0e90486714~tplv-o3syd03w52-origin-jpeg.jpeg?", "sku_name": "${list_sku_san_pham}[${index}]", "sku_original_price": ${price}, "sku_platform_discount": 0, "sku_sale_price": 1, "sku_seller_discount": 0, "sku_type": 3 }
    END
    log     ${data_item}
    ${sub_total}    set variable if    '${sub_total}'!='default'    ${sub_total}     ${price}
    ${data_item}    Convert List to String    ${data_item}
    ${data_str}     set variable     { "order_id": "", "order_status": ${order_status}, "buyer_message": "", "buyer_uid": "7494476762061441701", "cancel_order_sla": 1653709017, "delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}], "order_line_list": [ { "order_line_id": "576515151586167461", "sku_id": "1729428676191619870" } ], "package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 0, "original_total_product_price": 1, "platform_discount": 0, "seller_discount": 0, "shipping_fee": 0, "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": 0, "sub_total": ${sub_total}, "taxes": 0, "total_amount": ${price} }, "payment_method": "CASH_ON_DELIVERY", "receiver_address_updated": 0, "recipient_address": { "address_detail": "Địa chỉ 1", "address_line_list": [ "địa chỉ 2", "ee", "" ], "city": "${thanh_pho}", "district": "${khu_vuc}", "full_address": "${thanh_pho} - ${khu_vuc}", "name": "${ten_kh}", "phone": "${dien_thoai}", "region": "${phuong_xa}", "region_code": "VN", "state": "Ha Noi", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "TT1007500600", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=False
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=False
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200
    ${get_order_id}        Get data from response json     ${resp.json()}      $..order_id
    log to console      đã tạo đơn ${get_order_id}
    Return From Keyword    ${get_order_id}

Cập nhật đơn đặt hàng tiktok   #order_status = 112
    [Documentation]      ${sub_total}= tiền KHách cần trả, giảm giá hóa đơn = Tổng tiền hàng trừ đi tiền khách cần trả =
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}       ${order_id}     ${order_status}=112     ${sub_total}=default
    ${rand_str}     generate random string      10
    ${rand_num}     generate random string      8     [NUMBERS]
    ${ten_kh}       catenate        AUTO_NAME_${rand_str}
    ${dia_chi}      catenate        AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate        AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate        AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate        AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate        03${rand_num}
    ${length}       get length      ${list_sku_san_pham}
    ${data_item}        Create List
    FOR     ${index}    IN RANGE    ${length}
            ${resp}     api get thông tin hàng hóa trên sàn tiktok      ${input_tiktok}    ${list_sku_san_pham}[${index}]
            ${ten_hh_san}     set variable    ${resp.json()['Data'][0]['ItemName']}
            ${get_item_id}     set variable     ${resp.json()['Data'][0]['ItemId']}
            ${get_parent_item_id}     set variable     ${resp.json()['Data'][0]['ParentItemId']}
            ${get_map_id}     set variable     ${resp.json()['Data'][0]['Id']}
            ${price}     set variable    ${resp.json()['Data'][0]['Price']}
            append to list    ${data_item}    {"product_id": "${get_parent_item_id}", "product_name": "${ten_hh_san}", "quantity": 1, "seller_sku": "", "sku_display_status": ${order_status}, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/27c0818bb43940e5b4a07f0e90486714~tplv-o3syd03w52-origin-jpeg.jpeg?", "sku_name": "${list_sku_san_pham}[${index}]", "sku_original_price": ${price}, "sku_platform_discount": 0, "sku_sale_price": ${price}, "sku_seller_discount": 0, "sku_type": 3}], "order_line_list": [ { "order_line_id": "576515151586167461", "sku_id": "${get_item_id}" }
    END
    log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${sub_total}    set variable if    '${sub_total}'!='default'    ${sub_total}     ${price}
    ${data_str}     set variable     {"order_id": "${order_id}","order_status": ${order_status}, "buyer_message": "", "buyer_uid": "7494476762061441701", "cancel_order_sla": 1653709017, "delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}],"package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 0, "original_total_product_price": ${price}, "platform_discount": 0, "seller_discount": 0, "shipping_fee": 0, "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": 0, "sub_total": ${sub_total}, "taxes": 0, "total_amount": ${price}}, "payment_method": "CASH_ON_DELIVERY", "receiver_address_updated": 0, "recipient_address": { "address_detail": "${dia_chi}", "address_line_list": [], "city": "${khu_vuc}", "district": "${phuong_xa}", "full_address": "${dia_chi}", "name": "${ten_kh}", "phone": "${dien_thoai}", "region": "VN", "region_code": "VN", "state": "${thanh_pho}", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "111", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=False
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=False
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200