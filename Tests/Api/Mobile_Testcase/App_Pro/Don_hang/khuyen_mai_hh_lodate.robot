*** Settings ***
Resource          khuyen_mai_don_hang_kw.robot
Resource          ../../../../../Api/Mobile_Pro/khuyen_mai_hoa_don.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
${ma_hh_kv}                 hh_km_giam_gia_theo_sl_mua
${hh_lodate_km}             hh_lodate_km
${ten_lo}                   ABC
${product_code_fbpos}       AutoFBPosProductLodate
*** Test Cases ***
Đặt hàng có nhiều lodate của 1 hàng hóa
    [Tags]    KOL-19042        system    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa lodate KV đã được tạo        ${hh_lodate_km}          ${hh_lodate_km}     gia_ban=100000         ten_lo=${ten_lo}
    Tạo đơn hàng lodate trên mobile với nhiều lô   ${page_id_facebook}      ${social_id}        ${hh_lodate_km}            1                1

Đặt hàng có nhiều hàng lodate
    [Tags]    KOL-19043        system    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa lodate KV đã được tạo        ${hh_lodate_km}          ${hh_lodate_km}     gia_ban=100000         ten_lo=${ten_lo}
    Kiểm tra hàng hóa lodate KV đã được tạo        ${product_code_fbpos}    ${product_code_fbpos}
    Tạo đơn hàng trên mobile với nhiều hàng lodate  ${page_id_facebook}      ${social_id}   ${hh_lodate_km}     ${product_code_fbpos}       1    1

Hóa đơn có nhiều lodate của 1 hàng hóa
    [Tags]    KOL-19058        system    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa lodate KV đã được tạo        ${hh_lodate_km}          ${hh_lodate_km}     gia_ban=100000         ten_lo=${ten_lo}
    Lấy tồn kho của lô hàng hóa trong hàng hóa lodate       ${hh_lodate_km}     ABC
    Tạo biến thứ tự cho tồn kho của lô             ${ton_kho}       1
    Lấy tồn kho của lô hàng hóa trong hàng hóa lodate       ${hh_lodate_km}     DEF
    Tạo biến thứ tự cho tồn kho của lô             ${ton_kho}       2
    Tạo hóa đơn lodate trên mobile với nhiều lô    ${page_id_facebook}      ${social_id}     ${hh_lodate_km}     5      5
    Kiểm tra đã trừ tồn kho cho lô đã chọn trong hàng hóa   ${hh_lodate_km}     ABC     ${ton_kho_1}     5
    Kiểm tra đã trừ tồn kho cho lô đã chọn trong hàng hóa   ${hh_lodate_km}     DEF     ${ton_kho_2}     5

Hóa đơn có nhiều hàng lodate
    [Tags]    KOL-19059        system    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa lodate KV đã được tạo        ${hh_lodate_km}          ${hh_lodate_km}     gia_ban=100000         ten_lo=${ten_lo}
    Lấy tồn kho của lô hàng hóa trong hàng hóa lodate       ${hh_lodate_km}     ABC
    Tạo hóa đơn trên mobile có nhiều hàng lodate   ${page_id_facebook}      ${social_id}     ${hh_lodate_km}     5
    Kiểm tra đã trừ tồn kho cho lô đã chọn trong hàng hóa   ${hh_lodate_km}     ABC     ${ton_kho}     5

Hóa đơn có HH lodate quá số lượng tồn
    [Tags]    KOL-19067        system    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa lodate KV đã được tạo        ${hh_lodate_km}          ${hh_lodate_km}     gia_ban=100000         ten_lo=${ten_lo}
    Lấy tồn kho của lô hàng hóa trong hàng hóa lodate       ${hh_lodate_km}     ABC
    Tạo biến số lượng mua lớn hơn tồn kho hiện tại của hàng hóa     ${hh_lodate_km}     ABC     10
    Kiểm tra msg báo vượt quá số lượng tồn cho phép khi thanh toán      ${page_id_facebook}      ${social_id}     ${hh_lodate_km}     ${so_luong_lon_hon_ton_kho}

Hóa đơn có hàng lodate có thuộc tính + đơn vị tính
    [Tags]    KOL-19110    smoke    system    api-mobile    pro    live    dev     facebook
    Kiểm tra hiển thị msg "Cảnh báo/ Bạn chưa chọn lô cho sản phẩm" khi bỏ qua chọn lô cho sản phẩm      ${page_id_facebook}      ${social_id}     ${hh_lodate_km}     5

*** Keywords ***
Tạo biến số lượng mua lớn hơn tồn kho hiện tại của hàng hóa
    [Arguments]    ${ma_hh_lodate}     ${ten_lo}    ${so_luong_cong_them}
    ${ton_kho}     Lấy thông tin tồn kho của lô hàng hóa trong hàng hóa lodate       ${ma_hh_lodate}     ${ten_lo}
    ${so_luong}    evaluate    ${ton_kho}+${so_luong_cong_them}
    set test variable    ${so_luong_lon_hon_ton_kho}    ${so_luong}

Thay đổi tồn cho hàng hóa KV
    [Arguments]    ${ma_sp_kv}     ${ton}=random
    ${tinh_ton}                  generate random string      3   123456789
    ${ton_moi}    set variable if     '${ton}'!='random'     ${ton}    ${tinh_ton}
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Lấy tồn kho hàng hóa KV
    [Arguments]     ${ma_hh_kv}
    ${ton_kho}    Lấy thông tin tồn kho hh KV qua API    ${ma_hh_kv}
    set test variable     ${ton_kho}    ${ton_kho}

Lấy tồn kho của lô hàng hóa trong hàng hóa lodate
    [Arguments]    ${ma_hh_lodate}     ${ten_lo}
    ${ton_kho}    Lấy thông tin tồn kho của lô hàng hóa trong hàng hóa lodate     ${ma_hh_lodate}     ${ten_lo}
    set test variable    ${ton_kho}     ${ton_kho}

Tạo biến thứ tự cho tồn kho của lô
    [Arguments]    ${ton_kho}       ${number}
    set test variable    ${ton_kho_${number}}      ${ton_kho}

Kiểm tra đã trừ tồn kho cho lô đã chọn trong hàng hóa
    [Arguments]    ${ma_hh_lodate}     ${ten_lo}     ${ton_ban_dau}     ${so_luong_mua}
    ${ton_hien_tai}    Lấy thông tin tồn kho của lô hàng hóa trong hàng hóa lodate     ${ma_hh_lodate}     ${ten_lo}
    ${check}    evaluate    ${ton_ban_dau}-${so_luong_mua}
    should be equal    ${ton_hien_tai}      ${check}

Kiểm tra msg báo vượt quá số lượng tồn cho phép khi thanh toán
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong}
    ${check}    ${response}    run keyword and ignore error    Tạo hóa đơn trên mobile có nhiều hàng lodate   ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong}
    should be equal    ${response}    420 != 200

Tạo hóa đơn lodate trên mobile nhưng click bỏ qua chọn lô cho sản phẩm
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong}
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    # tt người dùng
#    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    get user id
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${fullname}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${price}          set variable    ${sp1_inf['Data'][0]['BasePrice']}
    ${product_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${product_code}      set variable     ${sp1_inf['Data'][0]['Code']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_mua}
    ${hsd_lo_1}    set variable     ${lodate1.json()['Data'][0]['Id']}
    ${amount}   evaluate     ${price}*${so_luong}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    ${body}    catenate    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${cust_id} , "Discount": 0, "FromFbPos": true, "InvoiceDetails": [ { "Discount": 0, "IsBatchExpireControl": false, "IsMaster": true, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${product_code}", "ProductId": ${product_id}, "Quantity": ${so_luong}, "Uuid": "" } ], "InvoicePromotions": [], "Payments": [ { "Amount": ${amount}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${amount}, "PriceBookId": 0, "SaleChannelId": ${sale_ch_id}, "SoldById": ${sold_id}, "Total": ${amount}, "TotalInvoice": ${amount}, "TotalPaymentInvoice": ${amount}, "UsingCod": 0, "Uuid": "" } }
    log    ${body}
    Create Session    API     ${API_URL_MOBILE}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    /invoices?v=1&widgetVersion=v3     data=${body}
    log    ${response.text}
    ${response}    set variable   ${response.text}
    [Return]      ${response}

Kiểm tra hiển thị msg "Cảnh báo/ Bạn chưa chọn lô cho sản phẩm" khi bỏ qua chọn lô cho sản phẩm
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong}
    ${response}    Tạo hóa đơn lodate trên mobile nhưng click bỏ qua chọn lô cho sản phẩm      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong}
    should contain    ${response}    chưa nhập Lô cho sản phẩm