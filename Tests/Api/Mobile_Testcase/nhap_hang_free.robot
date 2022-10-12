*** Settings ***
Resource      ../../../Tests/Api/Mobile_Testcase/Keyword/nhap_hang_keyword.robot
*** Variables ***

*** Test Cases ***
chọn hàng hóa có đon vị tính từ màn lọc theo tên hàng + Sửa thông tin hàng hóa trên phiếu nhập + thêm mới NCC chưa có + chưa thanh toán
    [Tags]     KOL-12471     api    system    mobile     free
    Kiểm tra nhà cung cấp đã được tạo                               ${nha_cung_cap_1}
    Kiểm tra hàng hóa đơn vị tính + phân loại đã được tạo           ${hh_kv_1}              auto_test
    #Chọn hàng hóa có đơn vị tính vào phiếu nhập => Màn chi tiết phiếu nhập hiển thị hàng hóa đã chọn
    Lấy tồn kho hàng hóa                                            ${hh_kv_1}              ton_kho_1
    Tạo Phiếu nhập hàng mới                                         ${hh_kv_1}              36              8899      ${nha_cung_cap_1}
    # Kiểm tra số lượng tồn kho của hàng hóa đã nhập
    Lấy tồn kho hàng hóa                                            ${hh_kv_1}              ton_kho_2
    Kiểm tra hàng hóa đã thay đổi tồn đúng sau nhập hàng            ${ton_kho_1}            ${ton_kho_2}    36

[Phiếu nhập - View] Xem danh sách phiếu nhập hàng mặc định
    [Tags]     KOL-12464    api    system    mobile     free
    Lấy thông tin màn hình đơn nhập hàng

[Phiếu nhập - Delete] Phiếu nhập có trạng thái đã nhập hàng
    [Tags]     KOL-12475     api    system    mobile     free
    Lấy thông tin công nợ hiện tại                  ${nha_cung_cap_1}
    Tạo Phiếu nhập hàng mới                         ${hh_kv_1}              36     8899         ${nha_cung_cap_1}
    Lấy thông tin phiếu hàng vừa tạo
    Lấy thông tin công nợ sau khi nhập hàng         ${nha_cung_cap_1}       ${ma_phieu_nh_hang}
    Kiểm tra lịch sử nhập hàng                      ${nha_cung_cap_1}       contain             ${ma_phieu_nh_hang}
    So sánh công nợ                                 more                    ${cong_no_1}        ${cong_no_sau}                  ${tien_nhap_hang_1}
    Xóa phiếu nhập hàng                             ${id_phieu_nh_hang}
    Lấy thông tin công nợ hiện tại                  ${nha_cung_cap_1}       cong_no_sau_xoa_ph_nhap
    Kiểm tra lịch sử nhập hàng                      ${nha_cung_cap_1}       not_contain         ${ma_phieu_nh_hang}
    So sánh công nợ                                 equal                   ${cong_no_1}        ${cong_no_sau_xoa_ph_nhap}     ${tien_nhap_hang_1}
