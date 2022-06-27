*** Settings ***
Library       String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api/api_hang_hoa.robot
Resource      ../../../Api/Mobile/api/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api/api_bao_cao_ban_hang.robot
Resource      ../../../Api/Mobile/api/api_khach_hang.robot
Resource      ../../../Api/Mobile/api/api_don_hang.robot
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

Kiểm tra chức năng đặt hàng từ icon giỏ hàng - chọn hàng hóa theo danh sách đã có + khách lẻ
    [Tags]    KOL-9154
    Tạo đơn hàng khách lẻ thanh toán đã giao

Kiểm tra chức năng tạo đơn hàng từ icon giỏ hàng - thêm mới hàng hóa chưa có trong danh sách + khách KV
    [Tags]    KOL-9148
    ${ten_hh}    generate random string      4    [NUMBERS]abcdef
    ${id_hh}    ${ma_hh}    ${gia_ban}    Tạo hàng hóa trên app      auto create hh ${ten_hh}    auto_test
    Tạo đơn hàng khách lẻ với sản phẩm vừa tạo     ${id_hh}    ${ma_hh}    ${gia_ban}

Kiểm tra update đơn đặt hàng và xử lý đơn
    [Tags]    KOL-9147
    ${ma_don_hang}    ${id_don_hang}    Tạo đơn hàng với KH xác định tại tab chưa xử lý    326295959
    ${ma_hoa_don}    ${id_hoa_don}    Update lại số lượng sản phẩm, tắt giao hàng và click Hoàn thành đơn tại tab chưa xử lý    326295959    ${ma_don_hang}    ${id_don_hang}
    Kiểm tra đơn hàng đã có tại tab đã giao    ${ma_hoa_don}
    ${ma_don_hang}    ${id_don_hang}    Tạo đơn hàng với KH xác định tại tab chưa xử lý    326295959
    ${ma_hoa_don}    ${id_hoa_don}    Update lại số lượng sản phẩm, Bật giao hàng và click Hoàn thành đơn tại tab chưa xử lý    326295959    ${ma_don_hang}    ${id_don_hang}
    Kiểm tra đơn hàng đã có tại tab đang giao    ${ma_hoa_don}


*** Keywords ***
Kiểm tra đơn hàng đã có tại tab đang giao
    [Arguments]    ${ma_hoa_don}
    ${list_hd}    Lấy Danh sách đơn hàng tại tab đang giao
    should contain    ${list_hd}    ${ma_hoa_don}

Kiểm tra đơn hàng đã có tại tab đã giao
    [Arguments]      ${ma_hoa_don}
    ${list_hd}    Lấy Danh sách đơn hàng tại tab đã giao
    should contain    ${list_hd}    ${ma_hoa_don}

Kiểm tra hiển thị bảng báo cáo thực thu list theo các ngày trong tháng
    ${today}    Get báo cáo saleByTime
    ${current_date}     Get Current Date
    ${date}     convert date    ${current_date}         result_format=['%d/%m/%Y']
    Should Be Equal As Strings      ${today}    ${date}