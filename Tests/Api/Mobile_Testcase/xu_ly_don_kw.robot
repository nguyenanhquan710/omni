*** Settings ***
Library       String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api_hang_hoa.robot
Resource      ../../../Api/Mobile/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api_bao_cao_ban_hang.robot
Resource      ../../../Api/Mobile/api_khach_hang.robot
Resource      ../../../Api/Mobile/api_don_hang.robot
Resource      ../../../Api/Mobile/api_mykiot.robot
Resource      ../../../Api/Mobile/api_man_hinh_tong_quan.robot
Resource      ../../../Api/Mobile/api_thiet_lap_gian_hang.robot
Resource      ../../../Api/Mobile/api_thu_chi.robot
Resource      ../../../Common/Lib/common_keywords.robot
Resource      ../../../Api/api_thietlap.robot
Resource      ../../../Api/Mobile/api_shopee.robot
Resource      ../../../Api/Mobile/api_xu_ly_don.robot

*** Keywords ***
Tap btn thu tiền và hiện message thu tiền thành công
    [Arguments]    ${invoice_id}    ${so_tien_thu}    ${ma_hoa_don}     ${sdt_kh}=0
    ${response}     Xử lý đơn bằng cách tap btn thu tiền                         ${invoice_id}    ${so_tien_thu}    ${sdt_kh}
    should contain    ${response.text}      Thanh toán thành công hóa đơn

Tạo đơn đặt hàng với khách KV đã thanh toán - có giao hàng - COD
    [Arguments]    ${product_name}     ${sdt_kh}       ${so_tien_kh_tra}=0
    ${response}    Tạo đơn hàng với khách KV đã thanh toán - có giao hàng - trả thiếu      ${product_name}     ${sdt_kh}       ${so_tien_kh_tra}
    ${ma_hoa_don}      get value from json    ${response.json()}       $..Code
    ${invoice_id}      get value from json    ${response.json()}       $.Id
    set test variable    ${id_hoa_don}        ${invoice_id}[0]
    set test variable    ${ma_hoa_don}        ${ma_hoa_don}[0]

Tạo đơn đặt hàng với khách KV đã thanh toán - không giao hàng - trả thiếu
    [Arguments]    ${product_name}     ${sdt_kh}       ${so_tien_kh_tra}
    ${response}    Tạo đơn hàng với khách KV đã thanh toán - không giao hàng - trả thiếu      ${product_name}     ${sdt_kh}       ${so_tien_kh_tra}
    ${ma_hoa_don}      get value from json    ${response.json()}       $..Code
    ${invoice_id}      get value from json    ${response.json()}       $.Id
    set test variable    ${id_hoa_don}        ${invoice_id}[0]
    set test variable    ${ma_hoa_don}        ${ma_hoa_don}[0]

Tạo đơn đặt hàng với khách KV đã thanh toán - có giao hàng - trả thiếu
    [Arguments]    ${product_name}     ${sdt_kh}       ${so_tien_kh_tra}
    ${response}    Tạo đơn hàng với khách KV đã thanh toán - có giao hàng - trả thiếu      ${product_name}     ${sdt_kh}       ${so_tien_kh_tra}
    ${ma_hoa_don}      get value from json    ${response.json()}       $..Code
    ${invoice_id}      get value from json    ${response.json()}       $.Id
    set test variable    ${id_hoa_don}        ${invoice_id}[0]
    set test variable    ${ma_hoa_don}        ${ma_hoa_don}[0]

Tạo đơn đặt hàng với khách lẻ đã thanh toán - ship COD
    [Arguments]    ${product_name}
    ${response}    Tạo đơn hàng với khách lẻ đã thanh toán - ship COD       ${product_name}
    ${ma_hoa_don}      get value from json    ${response.json()}       $..Code
    ${invoice_id}      get value from json    ${response.json()}       $.Id
    set test variable    ${id_hoa_don}        ${invoice_id}[0]
    set test variable    ${ma_hoa_don}        ${ma_hoa_don}[0]

Kiểm tra hóa đơn phát sinh có số HH thay đổi và giá thay đổi
    [Arguments]    ${input_order}        ${new_invoice_total}    ${new_total_quantity}
    ${response}     Get thông tin đơn hàng    ${input_order}
    ${total}    get value from json    ${response.json()}               $..TotalPrice
    ${total_quantity}       get value from json    ${response.json()}               $..variation_quantity_purchased
    should be equal as strings    ${total}[0]       ${new_invoice_total}
    should be equal as strings    ${total_quantity}[0]       ${new_total_quantity}

Xử lý đơn bằng cách xóa bớt hàng hóa và get mã hóa đơn
    [Documentation]    truyền vào mã hàng hóa giữ lại thanh toán
    [Arguments]     ${ma_hh_kv}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}
    ${response}     Xử lý đơn bằng cách xóa bớt hàng hóa của đơn đặt hàng khách lẻ đã thanh toán        ${ma_hh_kv}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}
    ${invoice_id}      get value from json    ${response.json()}               $.Id
    set test variable    ${id_hoa_don}          ${invoice_id}[0]

Tạo đơn đặt hàng khách lẻ đã thanh toán có 2 hàng hóa
    [Arguments]     ${ten_hang_hoa_1}        ${ten_hang_hoa_2}
    ${response}     Tạo đơn đặt hàng khách lẻ có 2 hàng hóa đã thanh toán       ${ten_hang_hoa_1}        ${ten_hang_hoa_2}
    ${ma_don_hang}      get value from json    ${response.json()}       $..Code
    ${order_detail_id}      get value from json    ${response.json()}       $.OrderDetails..Id
    ${OrderId}      get value from json    ${response.json()}               $.Id
    ${so_luong}     get value from json    ${response.json()}           $..Quantity
    set test variable    ${ma_don_hang}     ${ma_don_hang}[0]
    set test variable    ${order_detail_id}   ${order_detail_id}[0]
    set test variable    ${id_don_hang}         ${OrderId}[0]
    set test variable    ${so_luong}        ${so_luong}[0]

Kiểm tra cập nhật thời gian bán về quá khứ thành công
    [Arguments]     ${ma_don_hang}       ${order_detail_id}       ${time}=fix
    ${time}     run keyword if    '${time}'=='fix'    get current date
    ${date_time}        add time to date    ${time}     -7 days
    ${check}    ${response}   run keyword and ignore error     Update thời gian bán của đơn hàng thường         ${ma_don_hang}       ${order_detail_id}       ${date_time}
    should be equal as strings    ${response.status_code}      200

Kiểm tra cập nhật thời gian bán không được vượt thời gian hiện tại
    [Arguments]     ${ma_don_hang}       ${order_detail_id}       ${time}=fix
    ${time}     run keyword if    '${time}'=='fix'    get current date
    ${date_time}        add time to date    ${time}     7 days
    ${check}    ${response}   run keyword and ignore error     Update thời gian bán của đơn hàng thường         ${ma_don_hang}       ${order_detail_id}       ${date_time}
    log    ${response.text}
    should contain    ${response.text}      Vượt quá thời gian hiện tại

Xử lý đơn hàng đã thanh toán với khách KV
    [Arguments]     ${sdt_kh}     ${ten_hh_kv}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}
    ${response}     Xử lý đơn hàng đã thanh toán với khách hàng KV      ${sdt_kh}     ${ten_hh_kv}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}
    ${ma_hoa_don}    get value from json    ${response.json()}     $..Code
    set test variable    ${ma_hoa_don}      ${ma_hoa_don}[0]

Thay đổi số lượng HH, giảm giá HH trong đơn theo %
    [Arguments]     ${ten_hh_kv}     ${ma_don_hang}      ${OrderId}      ${so_luong}     ${so_luong_thay_doi}    ${%_gia_giam}
    ${response}     Xử lý đơn bằng cách thay đổi số lượng HH và giảm giá HH trong đơn theo %      ${ten_hh_kv}     ${ma_don_hang}      ${OrderId}      ${so_luong}     ${so_luong_thay_doi}    ${%_gia_giam}
    ${ma_hoa_don}    get value from json    ${response.json()}     $..Code
    ${so_luong}     get value from json    ${response.json()}     $..Quantity
    ${tong_tien}    get value from json    ${response.json()}     $..Amount
    set test variable    ${ma_hoa_don}      ${ma_hoa_don}[0]
    set test variable   ${so_luong}     ${so_luong}[0]
    set test variable   ${tong_tien}    ${tong_tien}[0]

Kiểm tra đơn hàng được cập nhật số lượng và giá sau khi xử lý đơn
    [Arguments]     ${ma_hoa_don}       ${so_luong}     ${gia}
    ${response}     Get thông tin đơn hàng          ${ma_hoa_don}
    ${tong_tien}    get value from json    ${response.json()}       $..TotalPrice
    ${sl_san_pham}  get value from json    ${response.json()}       $..variation_quantity_purchased
    should be equal    ${tong_tien}[0]     ${gia}
    should be equal    ${sl_san_pham}[0]     ${so_luong}

Tạo đơn hàng khách lẻ đã thanh toán theo tên hàng hóa
    [Arguments]     ${product_name}
    ${response}    Tạo hóa đơn thanh toán khách lẻ có bật giao hàng theo tên hàng hóa      ${product_name}
    ${invoice_id}      get value from json    ${response.json()}       $.Id
    ${ma_don_hang}    get value from json    ${response.json()}       $.Code
    set test variable    ${ma_don_hang}     ${ma_don_hang}[0]
    set test variable    ${invoice_id}     ${invoice_id}[0]

Tạo đơn đặt hàng đã thanh toán có giao hàng và KH xác định
    [Arguments]    ${sdt_kh}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${response}    Tạo đơn hàng đã thanh toán có giao hàng và KH xác định        ${sdt_kh}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${invoice_id}        get value from json    ${response.json()}       $.Id
    ${ma_don_hang}       get value from json    ${response.json()}       $.Code
    ${order_detail_id}   get value from json    ${response.json()}       $..OrderDetails[0].Id
    set test variable    ${order_detail_id}     ${order_detail_id}[0]
    set test variable    ${ma_don_hang}         ${ma_don_hang}[0]
    set test variable    ${id_don_hang}         ${invoice_id}[0]

Tạo mới KH KV
    [Arguments]    ${ten_kh}=random    ${dien_thoai}=random    ${dia_chi}=1A Yết Kiêu
    ${cus_inf}      Tạo khách hàng      ${ten_kh}    ${dien_thoai}    ${dia_chi}
    set test variable    ${cus_id}      ${cus_inf}[0]
    set test variable    ${cus_code}      ${cus_inf}[1]
    set test variable    ${cus_Name}      ${cus_inf}[2]
    set test variable    ${dien_thoai}      ${cus_inf}[3]

Tạo đơn hàng có bật giao hàng theo tên hàng hóa và id khách hàng
    [Arguments]    ${product_name}    ${sdt_kh}
    ${response}    Tạo đơn đặt hàng có bật giao hàng theo tên hàng hóa và id khách hàng        ${product_name}    ${sdt_kh}
    ${ma_don_hang}      get value from json    ${response.json()}       $..Code
    ${order_detail_id}      get value from json    ${response.json()}       $.OrderDetails..Id
    ${OrderId}      get value from json    ${response.json()}               $.Id
    ${so_luong}     get value from json    ${response.json()}           $..Quantity
    set test variable    ${ma_don_hang}     ${ma_don_hang}[0]
    set test variable    ${order_detail_id}   ${order_detail_id}[0]
    set test variable    ${id_don_hang}         ${OrderId}[0]
    set test variable    ${so_luong}        ${so_luong}[0]

Xử lý đơn với việc xóa bớt hàng hóa trong đơn
    [Arguments]     ${product_name}     ${ma_don_hang}      ${OrderId}     ${order_detail_id}     ${so_luong}
    Xử lý đơn bằng cách ấn thanh toán đơn hàng      ${product_name}     ${ma_don_hang}      ${OrderId}     ${order_detail_id}     ${so_luong}

Tạo đơn đặt hàng có 2 hàng hóa và get mã đơn hàng
    [Arguments]    ${ten_hang_hoa_1}        ${ten_hang_hoa_2}
    ${response}      Tạo đơn đặt hàng có 2 hàng hóa    ${ten_hang_hoa_1}        ${ten_hang_hoa_2}
    ${ma_don_hang}      get value from json    ${response.json()}       $..Code
    ${order_detail_id}      get value from json    ${response.json()}       $.OrderDetails..Id
    ${OrderId}      get value from json    ${response.json()}               $.Id
    ${so_luong}     get value from json    ${response.json()}           $..Quantity
    set test variable    ${ma_don_hang}     ${ma_don_hang}[0]
    set test variable    ${order_detail_id}   ${order_detail_id}[0]
    set test variable    ${id_don_hang}         ${OrderId}[0]
    set test variable    ${so_luong}        ${so_luong}[0]

Kiểm tra đơn hàng có trong tab Chưa xử lý
    [Arguments]    ${ma_don_hang}
    ${DS_don_hang}      Lấy Danh sách đơn hàng tại tab chưa xử lý
    should contain    ${DS_don_hang}        ${ma_don_hang}

Kiểm tra đơn hàng không còn trong tab Chưa xử lý
    [Arguments]    ${ma_don_hang}
    ${DS_don_hang}      Lấy Danh sách đơn hàng tại tab chưa xử lý
    should not contain    ${DS_don_hang}        ${ma_don_hang}

Kiểm tra đơn hàng đã có tại tab đã giao
    [Arguments]      ${ma_hoa_don}
    ${list_hd}    Lấy Danh sách đơn hàng tại tab đã giao
    should contain    ${list_hd}    ${ma_hoa_don}

Kiểm tra đơn hàng đã có tại tab đơn hủy
    [Arguments]      ${ma_hoa_don}
    FOR    ${i}     IN RANGE    ${retry}
        ${DS_don}    Lấy Danh sách đơn hàng tại tab đơn hủy
        ${check}     run keyword and return status    should contain    ${DS_don}    ${ma_hoa_don}
        exit for loop if    ${check}
        run keyword if    '${check}'=='False'    sleep    ${retry_interval}
        run keyword if    '${i}'=='4'    Fail    Đơn hàng không có tại tab đơn hủy
    END

Kiểm tra cộng nợ KH có thông tin của HĐ và Phiếu thu
    [Arguments]    ${sdt}       ${ma_hoa_don}
    ${resp}    Get thông tin công nợ của khách hàng         ${sdt}
    set test variable     ${ma_HD}      ${resp.json()['Data'][0]['DocumentCode']}
    should be equal    ${ma_hoa_don}        ${ma_HD}

Xử lý đơn tính vào công nợ và tạo hóa đơn thành công
    [Arguments]     ${sdt_kh}    ${ma_hh_kv}     ${ma_don_hang}      ${OrderId}     ${order_detail_id}
    ${response}     Xử lý đơn bằng cách ấn thanh toán đơn hàng và tính vào công nợ          ${sdt_kh}    ${ma_hh_kv}     ${ma_don_hang}      ${OrderId}     ${order_detail_id}
    ${ma_hoa_don}     get value from json    ${response.json()}       $..Code
    set test variable    ${ma_hoa_don}      ${ma_hoa_don}[0]
    should contain    ${ma_hoa_don}      HD

Tạo đơn hàng với khách hàng KV và tính vào công nợ
    [Arguments]     ${sdt_kh}    ${ten_pham_kv}    ${so_luong_hh}    ${tien_kh_tra}
    ${response}    Tạo đơn đặt hàng có Khách hàng và Tính vào công nợ      ${sdt_kh}    ${ten_pham_kv}    ${so_luong_hh}    ${tien_kh_tra}
    ${ma_don_hang}      get value from json    ${response.json()}       $..Code
    ${order_detail_id}      get value from json    ${response.json()}       $.OrderDetails..Id
    ${OrderId}      get value from json    ${response.json()}               $.Id
    ${so_luong}     get value from json    ${response.json()}           $..Quantity
    set test variable    ${ma_don_hang}     ${ma_don_hang}[0]
    set test variable    ${order_detail_id}   ${order_detail_id}[0]
    set test variable    ${id_don_hang}         ${OrderId}[0]
    set test variable    ${so_luong}        ${so_luong}[0]

Xử lý đơn sau đó kiểm tra số tiền khách cần trả và khách thanh toán
    [Arguments]    ${ma_hh_test_don_hang}     ${ma_don_hang}      ${OrderId}     ${order_detail_id}      ${so_luong}
    ${response}     Xử lý đơn bằng cách ấn thanh toán đơn hàng      ${ma_hh_test_don_hang}     ${ma_don_hang}      ${OrderId}     ${order_detail_id}      ${so_luong}
    ${amount_original}       get value from json    ${response.json()}   $..AmountOriginal
    should be equal        ${payming_amount}        ${amount_original}[0]

Tạo đơn đặt hàng với khách KV và nhập thông tin giao hàng
    [Arguments]    ${product_name}    ${sdt_kh}    ${ten_kh}    ${dia_chi}=auto    ${phuong}=auto
    ${response}    Tạo đơn đặt hàng có bật giao hàng theo tên hàng hóa và id khách hàng - nhập thông tin giao hàng   ${product_name}    ${sdt_kh}    ${ten_kh}    ${dia_chi}    ${phuong}
    ${ma_don_hang}      get value from json    ${response.json()}       $..Code
    ${order_detail_id}      get value from json    ${response.json()}       $.OrderDetails..Id
    ${OrderId}      get value from json    ${response.json()}               $.Id
    ${so_luong}     get value from json    ${response.json()}           $..Quantity
    set test variable    ${ma_don_hang}     ${ma_don_hang}[0]
    set test variable    ${order_detail_id}   ${order_detail_id}[0]
    set test variable    ${OrderId}         ${OrderId}[0]
    set test variable    ${so_luong}        ${so_luong}[0]

Tạo đơn đặt hàng KV theo id hàng hóa
    [Arguments]    ${id_hang_hoa}
    ${response}     Tạo đơn đặt hàng theo id hàng hóa                       ${id_hang_hoa}
    ${ma_don_hang}      get value from json    ${response.json()}       $..Code
    ${order_detail_id}      get value from json    ${response.json()}       $.OrderDetails..Id
    ${OrderId}      get value from json    ${response.json()}               $.Id
    ${so_luong}     get value from json    ${response.json()}           $..Quantity
    set test variable    ${ma_don_hang}     ${ma_don_hang}[0]
    set test variable    ${order_detail_id}   ${order_detail_id}[0]
    set test variable    ${OrderId}         ${OrderId}[0]
    set test variable    ${so_luong}        ${so_luong}[0]

Kiểm tra hàng hóa KV đã tạo
    [Arguments]     ${ten_hang_hoa}    ${nhom_hang}
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if    '${id_hang_hoa}'=='0'    Tạo hàng hóa trên app    ${ten_hang_hoa}    ${nhom_hang}

Kiểm tra nhóm hàng KV đã được tạo
    [Arguments]    ${ten_nhom_hang}
    ${id_nhom_hang}    Get ID nhóm hàng theo tên    ${ten_nhom_hang}
    run keyword if    '${id_nhom_hang}'=='0'    Tạo nhóm hàng     ${ten_nhom_hang}

Kiểm tra khách hàng KV đã tồn tại
    [Arguments]    ${sdt_kh}      ${ten_kh}=kh test don hang
    ${check}    ${cus_id}   run keyword and ignore error     Get ID Khách hàng theo số điện thoại Kh     ${sdt_kh}
    set test variable    ${cus_id}      ${cus_id}[0]
    run keyword if    '${check}'=='False'    Tạo khách hàng       ${ten_kh}        ${sdt_kh}

Set bearer token cho testcase mobile
    ${bearer}    get bearer token from app     ${retailer}     ${user_name}     ${password}
    set test variable    ${bearer}     ${bearer}

Get thông tin công nợ KH trước khi đặt hàng
    [Arguments]    ${sdt}
    ${cong_no}     Get công nợ của khách hàng theo sdt     ${sdt}
    set test variable    ${cong_no_truoc_order}     ${cong_no}

So sánh công nợ của khách hàng sau khi đặt hàng
    [Arguments]     ${sdt_kh}    ${cong_no_truoc}    ${check_num}
    ${cong_no_sau}    get công nợ của khách hàng theo sdt     ${sdt_kh}
    ${check}    evaluate     ${cong_no_sau}-${cong_no_truoc}
    should be equal as numbers     ${check}      ${check_num}

So sánh công nợ của khách hàng sau khi xử lý đơn
    [Arguments]    ${sdt_kh}    ${cong_no_truoc}    ${check_num}
    ${cong_no_sau}    get công nợ của khách hàng theo sdt     ${sdt_kh}
    ${check}    evaluate     ${cong_no_sau}-${cong_no_truoc}
    should be equal as numbers     ${check}      ${check_num}

Lấy thông tin đơn đặt hàng vừa tạo
    ${resp}    Lấy đơn đặt hàng trên màn hình đặt hàng
    set test variable     ${id_don_hang}      ${resp.json()['Data'][1]['Id']}
    set test variable     ${ma_don_hang}      ${resp.json()['Data'][1]['Code']}

Kiểm tra thông tin đơn hàng
    [Arguments]     ${id_don_hang}    @{check_msg}
    ${resp}    Get thông tin đơn hàng theo id     ${id_don_hang}
    should contains     ${resp.text}     @{check_msg}

Lấy ID hàng hóa KV
    [Arguments]    ${ten_hh_kv}
    ${id_hang_hoa}      Get ID hàng hóa theo tên hàng hóa       ${ten_hh_kv}
    set test variable    ${id_hang_hoa}       ${id_hang_hoa}

Xử lý đơn bằng cách xóa bớt hàng hóa đơn đặt hàng khách lẻ đã thanh toán
    [Arguments]    ${ten_hh_kv}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}
    ${response}    Xử lý đơn bằng cách xóa bớt hàng hóa của đơn đặt hàng khách lẻ đã thanh toán        ${ten_hh_kv}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}
    set test variable     ${ma_hoa_don}      ${response.json()['Code']}