*** Settings ***
Library       String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api/api_hang_hoa.robot
Resource      ../../../Api/Mobile/api/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api/api_bao_cao_ban_hang.robot
Resource      ../../../Api/Mobile/api/api_khach_hang.robot
Resource      ../../../Api/Mobile/api/api_don_hang.robot
Resource      ../../../Api/Mobile/api/api_thu_chi.robot

*** Test Cases ***
Tạo hàng hóa khi chọn nhập validate tên hàng hóa và nhóm hàng
    [Tags]    KOL-5517      KOL-9201
    ${ten_hh}    generate random string      4    [NUMBERS]abcdef
    ${id_hh}    Tạo hàng hóa trên app      auto create hh ${ten_hh}    auto_test
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${id_hh}

Kiểm tra màn hình Thực thu - gian hàng có active shopee
    [Tags]      KOL-9163
    Tạo đơn hàng khách lẻ thanh toán đã giao
    Kiểm tra hiển thị bảng báo cáo thực thu list theo các ngày trong tháng

Kiểm tra chức năng thêm mới khách hàng thành công
    [Tags]    KOL-9156
    Tạo khách hàng mới

Kiểm tra hủy đơn, thu tiền tại tab đã giao
    [Tags]    KOL-9157
    ${id_don_hang}  Tạo đơn hàng khách lẻ thanh toán đã giao
    Hủy đơn hàng vừa tạo    ${id_don_hang}

Kiểm tra chức năng tạo đơn hàng từ icon giỏ hàng - thêm mới hàng hóa chưa có trong danh sách + khách lẻ
    [Tags]    KOL-9155
    ${ten_hh}    generate random string      4    [NUMBERS]abcdef
    ${id_hh}    ${ma_hh}    ${gia_ban}    Tạo hàng hóa trên app      auto create hh ${ten_hh}    auto_test
    Tạo đơn hàng khách lẻ với sản phẩm vừa tạo     ${id_hh}    ${ma_hh}    ${gia_ban}
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${id_hh}

Kiểm tra chức năng đặt hàng từ icon giỏ hàng - chọn hàng hóa theo danh sách đã có + khách lẻ
    [Tags]    KOL-9154
    Tạo đơn hàng khách lẻ thanh toán đã giao

Kiểm tra chức năng tạo đơn hàng từ icon giỏ hàng - thêm mới hàng hóa chưa có trong danh sách + khách KV
    [Tags]    KOL-9148
    ${ten_hh}    generate random string      4    [NUMBERS]abcdef
    ${id_hh}    ${ma_hh}    ${gia_ban}    Tạo hàng hóa trên app      auto create hh ${ten_hh}    auto_test
    Tạo đơn hàng khách KV với sản phẩm vừa tạo      ${id_hh}    ${ma_hh}    ${gia_ban}
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${id_hh}

Automation tạo phiếu thu tiền mặt và hủy phiếu thu đã tạo
    [Tags]    KOL-8856
    Tạo phiếu thu tiền mặt
    Tạo phiếu chi qua ngân hàng

Thanh toán hết công nợ
    [Tags]    KOL-8224
    ${InvoiceId}  Tạo đơn hàng chưa thanh toán với khách hàng KV test công nợ
    Thanh toán công nợ      ${id_khach_hang_test_cong_no}        ${InvoiceId}

Kiểm tra thêm liên kết hàng thành công
    [Tags]    KOL-7353
    ${ten_hh}    generate random string      4    [NUMBERS]abcdef
    ${id_hh}    ${ma_hh}    ${gia_ban}    Tạo hàng hóa trên app      auto create hh ${ten_hh}    auto_test
    Chọn hàng hóa trên sàn TMDT để liên kết hàng hóa KV   ${ten_hh}    ${id_hh}    ${ma_hh}
    Liên kết hàng hóa                                     ${id_hh}
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${id_hh}

Kiểm tra hiển thị đơn hàng Tab đã giao
    [Tags]    KOL-6712
    ${InvoiceId}    ${Code}     Tạo đơn hàng khách lẻ chưa thu tiền ở trạng thái đang giao
    Click button hoàn thành để chuyển đơn hàng sang tab Đã giao với trạng thái 'giao thành công'    ${InvoiceId}
    ${orderId}    ${orderStatus}    ${TotalPrice}    Get thông tin đơn hàng đầu tiên trong tab Đã giao
    Kiểm tra hiển thị đơn hàng đầu tiên trong tab Đã giao   ${orderId}       ${Code}     ${orderStatus}      ${TotalPrice}     ${price}

Automation Kiểm tra Hiển thị thông tin hoá đơn (KH xác định)
    [Tags]    KOL-7178
    ${ten_hh}    generate random string      4    [NUMBERS]abcdef
    ${id_hh}    ${ma_hh}    ${gia_ban}    Tạo hàng hóa trên app      auto create hh ${ten_hh}    auto_test
    ${id_don_hang}      Tạo đơn hàng khách KV có trạng thái 'đang giao' với sản phẩm vừa tạo    ${id_hh}    ${ma_hh}    ${gia_ban}      ${ten_hh}
    ${Delivery}   ${TotalPrice}   ${Discount}    ${khach_can_tra}    ${khach_da_tra}    ${CreatedDate}      Get thông tin hóa đơn theo mã đơn hàng      ${id_don_hang}
    Kiểm tra hiển thị đúng thông tin đơn hàng trong hóa đơn     ${gia_ban}    ${Delivery}   ${TotalPrice}   ${Discount}    ${khach_can_tra}    ${khach_da_tra}    ${CreatedDate}
    Hủy hóa đơn theo mã đơn hàng    ${id_don_hang}
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${id_hh}

*** Keywords ***
Kiểm tra hiển thị bảng báo cáo thực thu list theo các ngày trong tháng
    ${today}    Get báo cáo saleByTime
    ${current_date}     Get Current Date
    ${date}     convert date    ${current_date}         result_format=['%d/%m/%Y']
    Should Be Equal As Strings      ${today}    ${date}

Kiểm tra hiển thị đơn hàng đầu tiên trong tab Đã giao
    [Arguments]    ${orderId}       ${Code}     ${orderStatus}      ${TotalPrice}       ${price}
    should be equal as strings    ${orderId}       ${Code}
    should be equal as strings    ${orderStatus}        COMPLETED
    should be equal as strings    ${TotalPrice}     ${price}

Kiểm tra hiển thị đúng thông tin đơn hàng trong hóa đơn
    [Arguments]   ${gia_ban}    ${Delivery}   ${TotalPrice}   ${Discount}    ${khach_can_tra}    ${khach_da_tra}    ${CreatedDate}
    should be equal as strings      ${Delivery}     Giao thường
    ${TotalPrice}      convert to string       ${TotalPrice}
    should contain       ${TotalPrice}      ${gia_ban}
    ${Discount}     convert to string    ${Discount}
    should contain       ${Discount}        0
    should be equal as strings      ${khach_can_tra}     ${TotalPrice}
    should be equal as strings      ${khach_da_tra}      0
    ${current_date}     get current date
    ${current_date}    Convert Date    ${current_date}      result_format=%Y-%m-%d
    should contain      ${CreatedDate}      ${current_date}
