*** Settings ***
Resource      ../../../Tests/Api/Mobile_Testcase/Keyword/nhap_hang_keyword.robot
*** Variables ***

*** Test Cases ***
[Phiếu nhập - Add] chọn hàng hóa có đon vị tính từ màn lọc theo tên hàng + Sửa thông tin hàng hóa trên phiếu nhập + thêm mới NCC chưa có + chưa thanh toán
    [Tags]     KOL-12471     api-mobile     system        free
    Kiểm tra nhà cung cấp đã được tạo                               ${nha_cung_cap_1}
    Kiểm tra hàng hóa đơn vị tính + phân loại đã được tạo           ${hh_kv_1}              auto_test
    Lấy tồn kho hàng hóa                                            ${hh_kv_1}              ton_kho_1
    Tạo Phiếu nhập hàng mới                                         ${hh_kv_1}              36              8899      ${nha_cung_cap_1}
    Lấy thông tin phiếu hàng vừa tạo
    # Kiểm tra số lượng tồn kho của hàng hóa đã nhập
    Lấy tồn kho hàng hóa                                            ${hh_kv_1}              ton_kho_2
    Kiểm tra hàng hóa đã thay đổi tồn đúng sau nhập hàng            ${ton_kho_1}            ${ton_kho_2}    36
    [Teardown]     run keyword and ignore error                     Xóa phiếu nhập hàng     ${id_phieu_nh_hang}

[Phiếu nhập - View] Xem danh sách phiếu nhập hàng mặc định
    [Tags]     KOL-12464    api-mobile     system        free
    Kiểm tra hiển thị mặc định của danh sách nhập hàng

[Phiếu nhập - Add] Thêm mới hàng hóa chưa có trên hệ thống vào phiếu nhập + thay đổi số lượng hàng nhập + thanh toán 1 phần
    [Tags]     KOL-12470    api-mobile     system        free
    [Setup]     Kiểm tra hàng hóa KV đã được tạo            ${hh_kv_2}     auto_test
    Tạo Phiếu nhập hàng mới                                 ${hh_kv_2}              36     8899         ${nha_cung_cap_1}    phuong_thuc_thanh_toan=Cash    so_tien_thanh_toan=50000
    Lấy thông tin phiếu hàng vừa tạo
    Kiểm tra phiếu nhập hàng đã thanh toán 1 phần           ${id_phieu_nh_hang}     50000    giam_gia_phieu_nhap=8899
    Kiểm tra công nợ đối với đơn thanh toán 1 phần          ${nha_cung_cap_1}       ${ma_phieu_nh_hang}     ${tien_chua_thanh_toan}
    [Teardown]     run keyword and ignore error             Xóa phiếu nhập hàng     ${id_phieu_nh_hang}

[Phiếu nhập - Delete] Phiếu nhập có trạng thái đã nhập hàng
    [Documentation]     Xác nhận hủy phiếu
    ...      expect: 1. Phiếu hủy không còn hiển thị trên danh sách quản lý nhập hàng
    ...      2. Các dữ liệu gắn với phiếu nhập đã hủy cũng bị xóa trên màn Thu chi, Lịch sử nhập hàng, , số lượng hàng tồn kho
    [Tags]     KOL-12475     api-mobile     system        free
    Lấy thông tin công nợ hiện tại                  ${nha_cung_cap_1}
    Lấy tồn kho hàng hóa                            ${hh_kv_1}              ton_kho_1
    Tạo Phiếu nhập hàng mới                         ${hh_kv_1}              36     8899         ${nha_cung_cap_1}
    Lấy thông tin phiếu hàng vừa tạo
    Lấy tồn kho hàng hóa                            ${hh_kv_1}              ton_kho_2
    Kiểm tra hàng hóa đã thay đổi tồn đúng sau nhập hàng                    ${ton_kho_1}            ${ton_kho_2}    36
    Lấy thông tin công nợ sau khi nhập hàng         ${nha_cung_cap_1}       ${ma_phieu_nh_hang}
    Kiểm tra lịch sử nhập hàng                      ${nha_cung_cap_1}       contain             ${ma_phieu_nh_hang}
    So sánh công nợ                                 more                    ${cong_no_1}        ${cong_no_sau}                  ${tien_nhap_hang_1}
    Xóa phiếu nhập hàng                             ${id_phieu_nh_hang}
    Kiểm tra phiếu nhập hàng ở tab đã hủy           ${ma_phieu_nh_hang}
    #Lịch sử nhập hàng
    Kiểm tra lịch sử nhập hàng                      ${nha_cung_cap_1}       not_contain         ${ma_phieu_nh_hang}
    Lấy thông tin công nợ hiện tại                  ${nha_cung_cap_1}       cong_no_sau_xoa_ph_nhap
    #công nợ NCC
    So sánh công nợ                                 equal                   ${cong_no_1}        ${cong_no_sau_xoa_ph_nhap}     ${tien_nhap_hang_1}
    # số lượng hàng tồn kho
    Lấy tồn kho hàng hóa                            ${hh_kv_1}              ton_kho_3
    Kiểm tra hàng hóa đã thay đổi tồn đúng sau nhập hàng                    ${ton_kho_1}            ${ton_kho_3}    0

[Phiếu nhập - Delete] Phiếu nhập có trạng thái đã hủy
    [Tags]     KOL-12474    api-mobile     system        free
    Lấy thông tin phiếu nhập hàng đã bị hủy

[Phiếu nhập - Add] Không chọn nhà cung cấp
    [Tags]     KOL-12473     api-mobile     system        free
    Tạo phiếu nhập hàng mới không nhập nhà cung cấp          ${hh_kv_1}              36              8899     # ${nha_cung_cap_1}

[Phiếu nhập - Add] Chọn nhiều hàng hóa từ màn lọc theo nhóm hàng + thêm hàng hóa vào chi tiết phiếu nhập + thanh toán hết cho NCC
    [Tags]     KOL-12469    api-mobile     system        free
    Lấy tồn kho hàng hóa                            ${hh_kv_1}              ton_kho_1_truoc
    Lấy tồn kho hàng hóa                            ${hh_kv_2}              ton_kho_2_truoc
    Tạo phiếu nhập hàng mới với nhiều sản phẩm      ${nha_cung_cap_1}       2000      12    Cash    10000     ${hh_kv_1}    ${hh_kv_2}
    Lấy thông tin phiếu hàng vừa tạo
    Lấy tồn kho hàng hóa                            ${hh_kv_1}              ton_kho_1_sau
    Kiểm tra hàng hóa đã thay đổi tồn đúng sau nhập hàng                    ${ton_kho_1_truoc}            ${ton_kho_1_sau}    6
    Lấy tồn kho hàng hóa                            ${hh_kv_2}              ton_kho_2_sau
    Kiểm tra hàng hóa đã thay đổi tồn đúng sau nhập hàng                    ${ton_kho_2_truoc}            ${ton_kho_2_sau}    6
    [Teardown]     run keyword and ignore error             Xóa phiếu nhập hàng     ${id_phieu_nh_hang}