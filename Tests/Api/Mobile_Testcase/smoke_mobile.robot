*** Settings ***
Library       String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api/api_hang_hoa.robot
Resource      ../../../Api/Mobile/api/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api/api_bao_cao_ban_hang.robot
Resource      ../../../Api/Mobile/api/api_khach_hang.robot
Resource      ../../../Api/Mobile/api/api_don_hang.robot
Resource      ../../../Api/Mobile/api/man_hinh_tong_quan.robot
Resource      ../../../Api/Mobile/api/thiet_lap_gian_hang.robot
Resource      ../../../Api/Mobile/api/api_thu_chi.robot
Resource      ../../../Common/Lib/common_keywords.robot

*** Test Cases ***
Tạo hàng hóa khi chọn nhập validate tên hàng hóa và nhóm hàng
    [Tags]    KOL-5517      KOL-9201
    ${ten_hh}    generate random string      4    [NUMBERS]abcdef
    ${id_hh}    Tạo hàng hóa trên app      auto create hh ${ten_hh}    auto_test
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${id_hh}[0]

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
    [Tags]    KOL-9147    KOL-9143
    [Documentation]        Case 9147 đã cover đủ 9143 (case 9143 bỏ qua bước tạo Hóa đơn C Thanh comment tại https://citigo.atlassian.net/browse/KOL-9143 )
    ${ma_don_hang}    ${id_don_hang}    Tạo đơn hàng với KH xác định tại tab chưa xử lý    326295959
    Kiểm tra đơn hàng đã có tại tab chưa xử lý          ${ma_don_hang}
    ${ma_hoa_don}    ${id_hoa_don}    Update lại số lượng sản phẩm, tắt giao hàng và click Hoàn thành đơn tại tab chưa xử lý    326295959    ${ma_don_hang}    ${id_don_hang}
    Kiểm tra đơn hàng đã có tại tab đã giao    ${ma_hoa_don}
    ${ma_don_hang}    ${id_don_hang}    Tạo đơn hàng với KH xác định tại tab chưa xử lý    326295959
    ${ma_hoa_don}    ${id_hoa_don}    Update lại số lượng sản phẩm, Bật giao hàng và click Hoàn thành đơn tại tab chưa xử lý    326295959    ${ma_don_hang}    ${id_don_hang}
    Kiểm tra đơn hàng đã có tại tab đã xử lý    ${ma_hoa_don}

Kiểm tra các action màn hình tổng quan
    [Tags]    KOL-9142
    Lấy thông tin dashboards analysis todo-work
    Lấy thông tin dashboards summary    Hôm nay
    Lấy thông tin dashboards product    Hôm nay
    Lấy thông tin analysis user-statistic

Kiểm tra chức năng đặt hàng từ icon giỏ hàng - chọn hàng hóa theo danh sách đã có + khách lẻ
    [Tags]    KOL-9141
    [Documentation]     đặt hàng từ icon giỏ hàng - chọn hàng hóa theo danh sách đã có + khách lẻ
    ${id_hh}    ${ma_hh}    ${gia_ban}    Tạo hàng hóa trên app      auto create tc 9141    auto_test
    ${ma_hoa_don}    ${id_hoa_don}    Tạo đơn đặt hàng với Khách lẻ, tắt giao hàng    ${id_hh}    ${ma_hh}    auto create tc 9141    ${gia_ban}
    Kiểm tra đơn hàng đã có tại tab chưa xử lý      ${ma_hoa_don}
    [Teardown]    run keyword and ignore error    run keywords      Xóa hàng hóa trên app    ${id_hh}    AND    Hủy đơn hàng tại tab chưa xử lý    ${id_hoa_don}

Thiết lập gian hàng check thông tin gian hàng
    [Tags]    KOL-7653
    Chỉnh sửa nội dung thông tin gian hàng qua API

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

Automation Chỉnh sửa hàng hóa với các trường bắt buộc và không bắt buộc
    [Tags]     KOL-7478
    ${ten_hh}    generate random string      4    [NUMBERS]abcdef
    ${id_hh}    ${ma_hh}    ${gia_ban}    Tạo hàng hóa trên app      auto hh tc 7478 ${ten_hh}    auto_test
    Chỉnh sửa hàng hóa và kiểm tra thông tin đã sửa    ${id_hh}    hh chỉnh sửa 7777777777    ${ma_hh}    2222    1111    3333    Chỉnh sửa mô tả lần 1
    [Teardown]     run keyword and ignore error     xóa hàng hóa trên app     ${id_hh}

*** Keywords ***
Chỉnh sửa hàng hóa và kiểm tra thông tin đã sửa
    [Arguments]    ${id_hh}    ${ten_hh}    ${ma_hh}    ${gia_ban}=0    ${gia_von}=0    ${ton_kho}=0    ${Description}=mô tả HH
    ${respone}    Chỉnh sửa lại HH đã tạo    ${id_hh}   ${ten_hh}    ${ma_hh}    ${gia_ban}    ${gia_von}    ${ton_kho}    ${Description}
    should contains    ${respone}    ${id_hh}    ${ten_hh}    ${ma_hh}    ${gia_ban}    ${Description}

Kiểm tra đơn hàng đã có tại tab chưa xử lý
    [Arguments]    ${ma_hoa_don}
    ${list_hd}    Lấy Danh sách đơn hàng tại tab chưa xử lý
    should contains    ${list_hd}    ${ma_hoa_don}

Kiểm tra đơn hàng đã có tại tab đã xử lý
    [Arguments]    ${ma_hoa_don}
    ${list_hd}    Lấy Danh sách đơn hàng tại tab đã xử lý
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