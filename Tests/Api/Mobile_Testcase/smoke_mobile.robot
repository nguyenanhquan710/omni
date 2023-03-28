*** Settings ***
Library       String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api_hang_hoa.robot
Resource      ../../../Api/Mobile/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api_bao_cao_ban_hang.robot
Resource      ../../../Api/Mobile/api_khach_hang.robot
Resource      ../../../Api/Mobile/api_don_hang.robot
Resource      ../../../Api/Mobile/api_man_hinh_tong_quan.robot
Resource      ../../../Api/Mobile/api_thiet_lap_gian_hang.robot
Resource      ../../../Api/Mobile/api_thu_chi.robot
Resource      ../../../Api/Mobile/api_dang_ky.robot
Resource      ../../../Common/Lib/common_keywords.robot

*** Test Cases ***
Đăng ký gian hàng mới
    [Tags]    smoke       system    api-mobile    free    dang-ky      register
    API đăng ký

Tạo hàng hóa khi chọn nhập validate tên hàng hóa và nhóm hàng
    [Tags]    KOL-5517      smoke       system    api-mobile    free
    Tạo hàng hóa với tên random trên app
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${id_hh}[0]

Kiểm tra thêm mới hàng hóa không sử dụng chức năng gợi ý tên hàng từ màn hình danh sách hàng hóa
    [Tags]    KOL-9201       smoke       system    api-mobile    free
    Tạo hàng hóa với tên random trên app
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${id_hh}[0]

Kiểm tra màn hình Thực thu - gian hàng có active shopee
    [Tags]      KOL-9163    smoke       system    api-mobile    free
    Tạo đơn hàng khách lẻ thanh toán đã giao
    Kiểm tra hiển thị bảng báo cáo thực thu list theo các ngày trong tháng

Kiểm tra chức năng thêm mới khách hàng thành công
    [Tags]    KOL-9156        smoke       system    api-mobile    free
    Tạo random khách hàng
    [Teardown]    run keyword and ignore error     Xóa Khách hàng theo ID    ${cus_inf}[0]

Kiểm tra hủy đơn, thu tiền tại tab đã giao
    [Tags]    KOL-9157        smoke       system    api-mobile    free
    Tạo đơn đặt hàng khách lẻ thanh toán đã giao
    Hủy đơn hàng vừa tạo    ${id_don_hang}

Kiểm tra chức năng tạo đơn hàng từ icon giỏ hàng - thêm mới hàng hóa chưa có trong danh sách + khách lẻ
    [Tags]    KOL-9155        smoke       system    api-mobile    free
    Tạo hàng hóa với tên random trên app
    Tạo đơn hàng khách lẻ với sản phẩm vừa tạo     ${id_hh}    ${ma_hh}    ${gia_ban}
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${id_hh}

Kiểm tra chức năng đặt hàng từ icon giỏ hàng - chọn hàng hóa theo danh sách đã có
    [Tags]    KOL-9154    smoke       system    api-mobile    free
    Tạo đơn hàng khách lẻ thanh toán đã giao

Kiểm tra chức năng tạo đơn hàng từ icon giỏ hàng - thêm mới hàng hóa chưa có trong danh sách + khách KV
    [Tags]    KOL-9148    smoke       system    api-mobile    free
    Tạo hàng hóa với tên random trên app
    Tạo đơn hàng khách KV với sản phẩm vừa tạo      ${id_hh}    ${ma_hh}    ${gia_ban}
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${id_hh}

Kiểm tra update đơn đặt hàng và xử lý đơn
    [Tags]    KOL-9147       smoke       system    api-mobile    free
    [Documentation]        Case 9147 đã cover đủ 9143 (case 9143 bỏ qua bước tạo Hóa đơn C Thanh comment tại https://citigo.atlassian.net/browse/KOL-9143 )
    Chọn khách hàng phù hợp môi trường
    Lấy thông tin hh đặt hàng
    Tạo đơn hàng với khách hàng xác định tại tab chưa xử lý    ${khach_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    Kiểm tra đơn hàng đã có tại tab chưa xử lý          ${ma_don_hang}
    Update số lượng sản phẩm, tắt giao hàng và click Hoàn thành đơn tại tab chưa xử lý    ${khach_hang}    ${ma_don_hang}    ${id_don_hang}
    ...      ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}     3
    Kiểm tra đơn hàng đã có tại tab đã giao    ${ma_hoa_don}
    Tạo đơn hàng với khách hàng xác định tại tab chưa xử lý    ${khach_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    Update số lượng sản phẩm, Bật giao hàng và click Hoàn thành đơn tại tab chưa xử lý    ${khach_hang}    ${ma_don_hang}    ${id_don_hang}
    ...      ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}     3
    Kiểm tra đơn hàng đã có tại tab đã xử lý    ${ma_hoa_don}

Kiểm tra các action màn hình tổng quan
    [Tags]    KOL-9142        smoke       system    api-mobile    free
    Lấy thông tin dashboards analysis todo-work
    Lấy thông tin dashboards summary    Hôm nay
    Lấy thông tin dashboards product    Hôm nay
    Lấy thông tin analysis user-statistic

Kiểm tra chức năng đặt hàng từ icon giỏ hàng - chọn hàng hóa theo danh sách đã có + khách lẻ
    [Tags]    KOL-9141       smoke       system    api-mobile    free
    [Documentation]     đặt hàng từ icon giỏ hàng - chọn hàng hóa theo danh sách đã có + khách lẻ
    Tạo hàng hóa auto create tc 9141
    Tạo đơn đặt hàng với Khách lẻ và tắt giao hàng    ${id_hh}    ${ma_hh}    auto create tc 9141    ${gia_ban}
    Kiểm tra đơn hàng đã có tại tab chưa xử lý      ${ma_hoa_don}
    [Teardown]    run keyword and ignore error    run keywords      Xóa hàng hóa trên app    ${id_hh}    AND    Hủy đơn hàng tại tab chưa xử lý    ${id_hoa_don}

Thiết lập gian hàng check thông tin gian hàng
    [Tags]    KOL-7653    smoke       system    api-mobile    free
    Random tên gian hàng và sdt
    Chỉnh sửa nội dung thông tin gian hàng qua API    xteamauto_${rand}     ${sdt}    1A Yết Kiêu, p Trần Hưng Đạo, q Hoàn Kiếm, Hà Nội

Automation tạo phiếu thu tiền mặt và hủy phiếu thu đã tạo
    [Tags]    KOL-8856    smoke       system    api-mobile    free
    Tạo phiếu thu tiền mặt
    Tạo phiếu chi qua ngân hàng

Thanh toán hết công nợ
    [Tags]    KOL-8224    smoke       system    api-mobile    free
    Tạo đơn đặt hàng chưa thanh toán với khách hàng KV test công nợ
    Thanh toán công nợ      ${id_khach_hang_test_cong_no}        ${InvoiceId}

Kiểm tra thêm liên kết hàng thành công
    [Tags]    KOL-7353    smoke       system    api-mobile    free
    Tạo hàng hóa với tên random trên app
    Chọn hàng hóa trên sàn TMDT để liên kết hàng hóa KV   ${ten_hh}    ${id_hh}    ${ma_hh}
    Liên kết hàng hóa                                     ${id_hh}
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${id_hh}

Automation Chỉnh sửa hàng hóa với các trường bắt buộc và không bắt buộc
    [Tags]     KOL-7478    smoke       system    api-mobile    free
    Tạo hàng hóa với tên random trên app
    Chỉnh sửa hàng hóa và kiểm tra thông tin đã sửa    ${id_hh}    hh chỉnh sửa 7777777777    ${ma_hh}    2222    1111    3333    Chỉnh sửa mô tả lần 1
    [Teardown]     run keyword and ignore error     xóa hàng hóa trên app     ${id_hh}

Kiểm tra button Hoàn thành với đơn chưa thu tiền tại Tab Đang giao với KH xác định
    [Tags]     KOL-6550    smoke       system    api-mobile    free
    [Documentation]    CHỈ CHẠY TRÊN MÔI TRƯỜNG xteamauto01 vì chưa giải quyết đc ID hàng hóa
    Lấy thông tin hh đặt hàng
    Chọn khách hàng phù hợp môi trường
    Tạo đơn đặt hàng chưa thanh toán có chọn khách hàng và bật giao hàng    ${khach_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    Kiểm tra đơn hàng đã có tại tab chưa xử lý     ${ma_don_hang}
    Xử lý đơn tại tab chưa xử lý bằng cách click hoàn thành thanh toán đơn chưa trả tiền    ${khach_hang}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    Kiểm tra đơn hàng đã có tại tab đã xử lý      ${ma_hoa_don}
    Click hoàn thành và thu tiền hóa đơn tại tab đã xử lý    ${khach_hang}    ${id_hoa_don}    ${gia_ban}
    Kiểm tra đơn hàng đã có tại tab đã giao     ${ma_hoa_don}

Check chức năng button Hoàn thành Đơn hàng CHƯA thu tiền tại taB Đã xử lý
    [Tags]     KOL-6652    smoke       system    api-mobile    free
    [Documentation]    CHỈ CHẠY TRÊN MÔI TRƯỜNG xteamauto01 vì chưa giải quyết đc ID hàng hóa
    Lấy thông tin hh đặt hàng
    Chọn khách hàng phù hợp môi trường
    Tạo đơn đặt hàng chưa thanh toán có chọn khách hàng và bật giao hàng    ${khach_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    Kiểm tra đơn hàng đã có tại tab chưa xử lý     ${ma_don_hang}
    Xử lý đơn tại tab chưa xử lý bằng cách click hoàn thành thanh toán đơn chưa trả tiền    ${khach_hang}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    Kiểm tra đơn hàng đã có tại tab đã xử lý      ${ma_hoa_don}
    Click hoàn thành và thu tiền hóa đơn tại tab đã xử lý    ${khach_hang}    ${id_hoa_don}    ${gia_ban}
    Kiểm tra đơn hàng đã có tại tab đã giao     ${ma_hoa_don}

Kiểm tra Hiển thị với đơn đã thu tiền tại Tab Đang giao với KH xác định
    [Tags]      KOL-6551    smoke       system    api-mobile    free
    Lấy thông tin hh đặt hàng
    Chọn khách hàng phù hợp môi trường
    Tạo đơn đặt hàng đã thanh toán có giao hàng và có KH xác định    ${khach_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    Kiểm tra đơn hàng đã có tại tab chưa xử lý     ${ma_don_hang}
    Xử lý đơn tại tab chưa xử lý bằng cách click hoàn thành thanh toán đơn đã trả tiền    ${khach_hang}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    Kiểm tra đơn hàng đã có tại tab đã xử lý      ${ma_hoa_don}
    Click hoàn thành với đơn đã trả tiền tại tab Đã xử lý    ${id_hoa_don}
    Kiểm tra đơn hàng đã có tại tab đã giao     ${ma_hoa_don}

Kiểm tra hiển thị đơn hàng Tab đã giao
    [Tags]    KOL-6712    smoke       system    api-mobile    free
    Tạo đơn đặt hàng khách lẻ chưa thu tiền ở trạng thái đang giao
    Click button hoàn thành để chuyển đơn hàng sang tab Đã giao với trạng thái 'giao thành công'    ${InvoiceId}
    Lấy thông tin đơn hàng đầu tiên trong tab Đã giao
    Kiểm tra hiển thị đơn hàng đầu tiên trong tab Đã giao   ${orderId}       ${Code}     ${orderStatus}      ${TotalPrice}     ${price}

Automation Kiểm tra Hiển thị thông tin hoá đơn (KH xác định)
    [Tags]    KOL-7178   smoke       system    api-mobile    free
    Tạo hàng hóa với tên random trên app
    Tạo đơn hàng khách KV trạng thái 'đang giao' với sản phẩm vừa tạo   ${id_hh}    ${ma_hh}    ${gia_ban}      ${ten_hh}
    Lấy thông tin hóa đơn theo mã đơn hàng      ${id_don_hang}
    Kiểm tra hiển thị đúng thông tin đơn hàng trong hóa đơn     ${gia_ban}    ${Delivery}   ${TotalPrice}   ${Discount}    ${khach_can_tra}    ${khach_da_tra}    ${CreatedDate}
    Hủy hóa đơn theo mã đơn hàng    ${id_don_hang}
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${id_hh}

Kiểm tra Hiển thị thông tin hoá đơn với KH xác định
    [Tags]     KOL-7265    smoke       system    api-mobile    free
    Lấy thông tin hh đặt hàng
    Lấy thông tin hh đặt hàng với hh thứ 2
    Chọn khách hàng phù hợp môi trường
    Tạo hóa đơn thường với hai hàng hóa KV có khách hàng và bật giao hàng          ${khach_hang}    ${id_hh}    ${ma_hh}    ${gia_ban}      ${ten_hh}
    ...     ${id_hh_2}    ${ma_hh_2}    ${gia_ban_2}      ${ten_hh_2}
    Kiểm tra đơn hàng đã có tại tab đã xử lý     ${ma_don_hang}
    Lấy thông tin hóa đơn theo mã đơn hàng      ${InvoiceId}
    Tính tiền hàng KOL-7265
    Kiểm tra hiển thị đúng thông tin đơn hàng trong hóa đơn     ${tong_gia_ban}    ${Delivery}   ${TotalPrice}   ${Discount}    ${khach_can_tra}    ${khach_da_tra}    ${CreatedDate}
    [Teardown]    Hủy hóa đơn theo mã đơn hàng    ${InvoiceId}

Automation Tạo KH mơi, sửa thông tin KH, xóa KH vừa tạo
    [Tags]    KOL-7458      smoke       system    api-mobile    free
    Tạo random khách hàng
    Sửa thông tin khách hàng theo ID    ${cus_inf}[0]    ${cus_inf}[1]   ${cus_inf}[2]
    Xóa Khách hàng theo ID      ${cus_inf}[0]

*** Keywords ***
Tạo đơn đặt hàng đã thanh toán có giao hàng và có KH xác định
    [Arguments]    ${khach_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${response}    Tạo đơn hàng đã thanh toán có giao hàng và KH xác định    ${khach_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${invoice_id}        get value from json    ${response.json()}       $.Id
    ${ma_don_hang}       get value from json    ${response.json()}       $.Code
    set test variable    ${ma_don_hang}         ${ma_don_hang}[0]
    set test variable    ${id_don_hang}         ${invoice_id}[0]

Tính tiền hàng KOL-7265
    ${gia_ban}    evaluate     ${gia_ban_2}+${gia_ban}
    ${gia_ban}    convert to string    ${gia_ban}
    set test variable     ${tong_gia_ban}     ${gia_ban}

Chọn khách hàng phù hợp môi trường
    ${khach_hang}    set variable if     '${env}'=='xteamautotest_app'      0325245256
    ...                                  '${env}'=='xteamauto01_app'        0345213569
    ...                                  '${env}'=='autofreeline02'        0994591252
    set test variable    ${khach_hang}    ${khach_hang}

Lấy thông tin hh đặt hàng với hh thứ 2
    @{hh_inf_2}    Get thông tin hàng hóa bán chạy nhất theo số thứ tự    4
    set test variable    ${id_hh_2}    ${hh_inf_2}[0]
    set test variable    ${ten_hh_2}    ${hh_inf_2}[2]
    set test variable    ${ma_hh_2}    ${hh_inf_2}[3]
    set test variable    ${gia_ban_2}    ${hh_inf_2}[4]

Lấy thông tin hh đặt hàng
    @{hh_inf}    Get thông tin hàng hóa bán chạy nhất theo số thứ tự    0
    set test variable    ${id_hh}    ${hh_inf}[0]
#    ${id_nhom_hh}    set test variable    ${hh_inf}[1]
    set test variable    ${ten_hh}    ${hh_inf}[2]
    set test variable    ${ma_hh}    ${hh_inf}[3]
    set test variable    ${gia_ban}    ${hh_inf}[4]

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

Tạo hàng hóa với tên random trên app
    ${ten_hh}    generate random string      4    [NUMBERS]abcdef
    ${id_hh}     ${ma_hh}    ${gia_ban}      Tạo hàng hóa trên app      auto create hh ${ten_hh}    auto_test
    set test variable    ${ten_hh}   ${ten_hh}
    set test variable    ${id_hh}    ${id_hh}
    set test variable    ${ma_hh}    ${ma_hh}
    set test variable    ${gia_ban}  ${gia_ban}

Tạo hàng hóa auto create tc 9141
    ${id_hh}    ${ma_hh}    ${gia_ban}    Tạo hàng hóa trên app      auto create tc 9141    auto_test
    set test variable    ${id_hh}    ${id_hh}
    set test variable    ${ma_hh}    ${ma_hh}
    set test variable    ${gia_ban}  ${gia_ban}

Tạo random khách hàng
    ${cus_inf}    Tạo khách hàng
    set test variable       ${cus_inf}      ${cus_inf}

Tạo đơn đặt hàng khách lẻ thanh toán đã giao
    ${id_don_hang}  Tạo đơn hàng khách lẻ thanh toán đã giao
    set test variable    ${id_don_hang}     ${id_don_hang}

Random tên gian hàng và sdt
    ${rand}    generate random string     4    [NUMBER]
    ${sdt}    generate random string     7    [NUMBER]
    set test variable    ${rand}    ${rand}
    set test variable    ${sdt}    ${sdt}

Tạo đơn đặt hàng chưa thanh toán với khách hàng KV test công nợ
    ${InvoiceId}  Tạo đơn hàng chưa thanh toán với khách hàng KV test công nợ
    set test variable   ${InvoiceId}        ${InvoiceId}

Xử lý đơn tại tab chưa xử lý bằng cách click hoàn thành thanh toán đơn đã trả tiền
    [Arguments]    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${ma_hoa_don}    ${id_hoa_don}    Xử lý đơn tại tab chưa xử lý click hoàn thành thanh toán đơn đã trả tiền    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    set test variable    ${ma_hoa_don}      ${ma_hoa_don}
    set test variable    ${id_hoa_don}      ${id_hoa_don}

Xử lý đơn tại tab chưa xử lý bằng cách click hoàn thành thanh toán đơn chưa trả tiền
    [Arguments]    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${ma_hoa_don}    ${id_hoa_don}    Xử lý đơn tại tab chưa xử lý click hoàn thành thanh toán đơn chưa trả tiền    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    set test variable    ${ma_hoa_don}      ${ma_hoa_don}
    set test variable    ${id_hoa_don}      ${id_hoa_don}

Tạo đơn đặt hàng chưa thanh toán có chọn khách hàng và bật giao hàng
    [Arguments]    ${sdt_kh}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${ma_don_hang}    ${id_don_hang}    Tạo đơn hàng chưa thanh toán có chọn khách hàng và bật giao hàng        ${sdt_kh}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    set test variable    ${ma_don_hang}      ${ma_don_hang}
    set test variable    ${id_don_hang}      ${id_don_hang}

Tạo đơn hàng với khách hàng xác định tại tab chưa xử lý
    [Arguments]    ${sdt_kh}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${ma_don_hang}    ${id_don_hang}    Tạo đơn hàng với KH xác định tại tab chưa xử lý    ${sdt_kh}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    set test variable    ${ma_don_hang}    ${ma_don_hang}
    set test variable    ${id_don_hang}    ${id_don_hang}

Update số lượng sản phẩm, tắt giao hàng và click Hoàn thành đơn tại tab chưa xử lý
    [Arguments]    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}     ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}     ${so_luong_mua}
    ${ma_hoa_don}    ${id_hoa_don}    Update lại số lượng sản phẩm, tắt giao hàng và click Hoàn thành đơn tại tab chưa xử lý    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}     ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}     ${so_luong_mua}
    set test variable       ${ma_hoa_don}       ${ma_hoa_don}
    set test variable       ${id_hoa_don}       ${id_hoa_don}

Update số lượng sản phẩm, Bật giao hàng và click Hoàn thành đơn tại tab chưa xử lý
    [Arguments]    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}     ${so_luong_mua}
    ${ma_hoa_don}    ${id_hoa_don}    Update lại số lượng sản phẩm, Bật giao hàng và click Hoàn thành đơn tại tab chưa xử lý        ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}     ${so_luong_mua}
    set test variable    ${ma_hoa_don}  ${ma_hoa_don}
    set test variable    ${id_hoa_don}  ${id_hoa_don}

Tạo đơn đặt hàng với Khách lẻ và tắt giao hàng
    [Arguments]    ${id_hh}    ${ma_hh}    ${ten_hh}    ${gia_ban}
    ${ma_hoa_don}    ${id_hoa_don}    Tạo đơn đặt hàng với Khách lẻ, tắt giao hàng      ${id_hh}    ${ma_hh}    ${ten_hh}    ${gia_ban}
    set test variable    ${ma_hoa_don}  ${ma_hoa_don}
    set test variable    ${id_hoa_don}  ${id_hoa_don}

Tạo đơn đặt hàng khách lẻ chưa thu tiền ở trạng thái đang giao
    ${InvoiceId}    ${Code}     Tạo đơn hàng khách lẻ chưa thu tiền ở trạng thái đang giao
    set test variable       ${InvoiceId}        ${InvoiceId}
    set test variable       ${Code}             ${Code}

Lấy thông tin đơn hàng đầu tiên trong tab Đã giao
    ${orderId}    ${orderStatus}    ${TotalPrice}    Get thông tin đơn hàng đầu tiên trong tab Đã giao
    set test variable   ${orderId}  ${orderId}
    set test variable   ${orderStatus}  ${orderStatus}
    set test variable   ${TotalPrice}   ${TotalPrice}

Tạo đơn hàng khách KV trạng thái 'đang giao' với sản phẩm vừa tạo
    [Arguments]    ${id_hh}    ${ma_hh}    ${gia_ban}      ${ten_hh}
    ${id_don_hang}      Tạo đơn hàng khách KV có trạng thái 'đang giao' với sản phẩm vừa tạo    ${id_hh}    ${ma_hh}    ${gia_ban}      ${ten_hh}
    set test variable    ${id_don_hang}     ${id_don_hang}

Lấy thông tin hóa đơn theo mã đơn hàng
    [Arguments]    ${id_don_hang}
    ${Delivery}   ${TotalPrice}   ${Discount}    ${khach_can_tra}    ${khach_da_tra}    ${CreatedDate}      Get thông tin hóa đơn theo mã đơn hàng      ${id_don_hang}
    set test variable    ${Delivery}        ${Delivery}
    set test variable    ${TotalPrice}      ${TotalPrice}
    set test variable    ${Discount}        ${Discount}
    set test variable    ${khach_can_tra}   ${khach_can_tra}
    set test variable    ${khach_da_tra}    ${khach_da_tra}
    set test variable    ${CreatedDate}      ${CreatedDate}

Tạo hóa đơn thường với hai hàng hóa KV có khách hàng và bật giao hàng
    [Arguments]    ${sdt_kh}    ${id_hh_1}    ${ma_hh_1}    ${gia_ban_1}      ${ten_hh_1}    ${id_hh_2}     ${ma_hh_2}    ${gia_ban_2}    ${ten_hh_2}
    ${ma_don_hang}    ${InvoiceId}    Tạo hóa đơn thường với hai hàng hóa Kv có KH và bật giao hàng    ${sdt_kh}    ${id_hh_1}    ${ma_hh_1}    ${gia_ban_1}      ${ten_hh_1}    ${id_hh_2}     ${ma_hh_2}    ${gia_ban_2}    ${ten_hh_2}
    set test variable    ${ma_don_hang}    ${ma_don_hang}
    set test variable    ${InvoiceId}      ${InvoiceId}