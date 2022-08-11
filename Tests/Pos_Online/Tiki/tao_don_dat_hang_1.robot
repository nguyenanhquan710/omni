*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/da_xu_ly.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/dang_giao.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/don_huy.robot
Resource           ../../../Api/Pos_Online/api_tiki.robot
Resource           ../../../Api/api_tiki.robot
Resource           ../../../Web/KiotViet/Thiet_Lap/quan_ly_nguoi_dung.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
@{ten_sp_tren_san_tiki}             SP test don POS OL TIKI chua xu ly
@{SKU_sp_tren_san_tiki}             TIKI001
@{so_luong_sp_tiki}                 1
@{gia_san_pham}                     50000
@{list_ten_sp_tren_san_tiki}        Balo cho bé     Muối sấy Ngọc Yến           Nắp cốc silicon
@{List_SKU_sp_tren_san_tiki}        TIKI001     AUTOinventoryCaseTiki      TIKI003
@{list_so_luong_sp_tiki}            1           2            3
@{list_gia_san_pham}                50000       30000        20000
*** Test Cases ***

[Tiki] Tạo đơn hàng dropship trên sàn tiki đồng bộ về tab Chưa xử lý
    [Documentation]   Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = queueing "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " chưa xử lý " và phương thức vận chuyển = Giao từ nhà bán
    [Tags]            	KOL-6812     dev    pos     tiki    system
    Tạo đơn hàng tiki trên posonline             ${tiki_shop}      ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}     dropship      queueing
    Đăng nhập quản lý trên Kiotviet              ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'     ${order_sn}
    Kiểm tra phương thức vận chuyển mô hình dropship trong đơn Tiki      ${order_sn}
    [Teardown]    close all browsers

[Tiki] Tạo đơn hàng seller_delivery trên sàn tiki đồng bộ về tab Chưa xử lý
    [Documentation]   Tạo Đơn hàng mô hình seller_delivery trên sàn TIKI có trạng thái "Statuses = queueing "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " chưa xử lý " và phương thức vận chuyển = Nhà bán vận hành
    [Tags]            	KOL-6844     dev    pos     tiki    system
    Tạo đơn hàng tiki trên posonline             ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      seller_delivery      queueing
    Đăng nhập quản lý trên Kiotviet              ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'     ${order_sn}
    Kiểm tra phương thức vận chuyển mô hình seller_delivery trong đơn tiki      ${order_sn}
    [Teardown]    close all browsers

[Tiki] Tạo đơn hàng tiki_delivery trên sàn tiki đồng bộ về tab Chưa xử lý
    [Documentation]   Tạo Đơn hàng mô hình tiki_delivery trên sàn TIKI có trạng thái "Statuses = queueing "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " chưa xử lý " và phương thức vận chuyển = Tiki giao hàng
    [Tags]            	  KOL-6846    dev    pos        tiki     system
    Tạo đơn hàng tiki trên posonline             ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}     tiki_delivery      queueing
    Đăng nhập quản lý trên Kiotviet              ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'     ${order_sn}
    Kiểm tra phương thức vận chuyển mô hình tiki_delivery trong đơn Tiki     ${order_sn}
    [Teardown]    close all browsers

[Tiki] Tạo đơn hàng mô hình cross_border trên sàn tiki đồng bộ về tab Chưa xử lý
    [Documentation]   Tạo Đơn hàng mô hình cross_border trên sàn TIKI có trạng thái "Statuses = queueing "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " chưa xử lý "
    [Tags]            	   KOL-6847    dev    pos       tiki    system
    Tạo đơn hàng tiki trên posonline             ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}     cross_border      queueing
    Đăng nhập quản lý trên Kiotviet              ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'     ${order_sn}
    Kiểm tra phương thức vận chuyển mô hình cross_border trong đơn Tiki     ${order_sn}
    [Teardown]    close all browsers

[Tiki] Tạo đơn hàng có 3 hàng hóa trên sàn tiki
    [Documentation]    Tạo Đơn hàng có 3 hàng hóa trên sàn TIKI có trạng thái "Statuses = queueing "
          ...          EXPECT: Hiển thị ra danh sách 2 hàng và 'xem thêm' trong DS " chưa xử lý "
          ...          Click vào xem thêm sẽ show ra hàng hóa còn lại
    [Tags]             KOL-6805     dev    pos      tiki
    Tạo đơn hàng tiki trên posonline             ${tiki_shop}     ${List_SKU_sp_tren_san_tiki}    ${list_ten_sp_tren_san_tiki}    ${list_gia_san_pham}
    ...    ${list_so_luong_sp_tiki}     dropship      queueing
    Đăng nhập quản lý trên Kiotviet              ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng                                           ${order_sn}
    Kiểm tra giao diện hiển thị ra danh sách 2 hàng và button xem thêm
    [Teardown]    close all browsers

[Tiki] Kiểm tra thông tin chi tiết đơn hàng
    [Documentation]    Tạo Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing "
    ...                EXPECT: Kiểm tra cột tổng đơn hàng : Hiển thị sô tiền = 100k (= grand_total truyền vào) , phương thức thanh toán = Thanh toán tiền mặt khi nhận hàng
    ...                số lương hàng hóa trong đơn = x1, ngày đặt hàng hiển thị đúng với thời gian đặt hàng trên sàn.
    [Tags]             KOL-6848      dev      pos     tiki    system
     Tạo đơn hàng tiki trên posonline             ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}     dropship      queueing
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng                                      ${order_sn}
    Kiểm tra cột tổng đơn hàng Tiki                        ${order_sn}
    Kiểm tra số lượng sản phẩm trong đơn Tiki              ${order_sn}
    Get thông tin đơn hàng Posonline Tiki qua API                 ${Tiki_shop}       ${order_sn}
    Verify hiển thị đúng ngày đặt hàng của đơn hàng Tiki trên sàn       ${get_created_at}
    Kiểm tra cột trạng thái đơn                            ${order_sn}     ${get_available_confirm_sla}
    [Teardown]    close all browsers

[Tiki] Xác nhận còn hàng đơn dropship Tiki
    [Documentation]     Tạo Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing ". click "Xác nhận đơn" chọn còn hàng
    ...                 EXPECT: Xác nhận còn hàng thành công đơn hàng chuyển từ tab "chưa xử lý" sang tab "đã xử lý"
    [Tags]           KOL-6875    dev      pos     tiki    system
    Tạo đơn hàng tiki trên posonline             ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}     dropship      queueing
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng                                      ${order_sn}
    Xác nhận còn hàng đơn Tiki
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'                ${order_sn}
    [Teardown]    close all browsers

[Tiki] Xác nhận hết hàng đơn dropship Tiki
    [Documentation]     Tạo Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing ". click "Xác nhận đơn" chọn hết hàng
    ...                 EXPECT: Xác nhận hết hàng thành công đơn hàng chuyển từ tab "chưa xử lý" sang tab "đã hủy"
    [Tags]           	KOL-6876    dev      pos        tiki      system
    Tạo đơn hàng tiki trên posonline             ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}     dropship      queueing
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng                                      ${order_sn}
    Xác nhận hết hàng đơn Tiki
    Kiểm tra đơn hàng không ở trong DS 'Chưa xử lý'        ${order_sn}
  # Kiểm tra đơn hàng ở trong DS 'Đơn hủy'                 ${order_sn}     #chưa làm đồng bộ tiki về tab đã hủy
    [Teardown]    close all browsers

[Tiki] Check user không có quyền xác nhận hết hàng đơn Tiki
    [Documentation]     Tạo Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing ". Đăng nhập user không có quyền Giao dịch > Hóa đơn > Xóa
     ...                EXPECT: click "Xác nhận đơn" ẩn button "hết hàng"
    [Tags]           	KOL-7257    dev      pos        tiki
    Tạo đơn hàng tiki trên posonline             ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}     dropship      queueing
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Tạo người dùng mới         Nguyễn Thị An       Annt
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng         ${new_user}
    Click Phân Quyền
    Click phân quyền cho Giao dịch - Hóa đơn
    Tich chọn tắt chức năng trong Giao dịch - Hóa đơn       Xóa
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới            ${new_user}       ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng                                      ${order_sn}
    Check user không có quyền xác nhận hết hàng tiki
    [Teardown]    close all browsers

[Tiki] Xác nhận còn hàng đơn seller_delivery Tiki
    [Documentation]     Tạo Đơn hàng seller_delivery trên sàn TIKI có trạng thái "Statuses = queueing ". click "Xác nhận đơn" chọn còn hàng
    ...                 EXPECT: Xác nhận còn hàng thành công đơn hàng chuyển từ tab "chưa xử lý" sang tab "đang giao"
    [Tags]              KOL-6914     dev      pos     tiki      system
    Tạo đơn hàng tiki trên posonline             ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}     seller_delivery      queueing
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng                                      ${order_sn}
    Xác nhận còn hàng đơn Tiki
    Kiểm tra đơn hàng ở trong DS 'Đang giao'               ${order_sn}
    [Teardown]    close all browsers

[Tiki] Xác nhận hết hàng đơn seller_delivery Tiki
    [Documentation]     Tạo Đơn hàng seller_delivery trên sàn TIKI có trạng thái "Statuses = queueing ". click "Xác nhận đơn" chọn hết hàng
    ...                 EXPECT: Xác nhận hết hàng thành công đơn hàng chuyển từ tab "chưa xử lý" sang tab "đã hủy"
    [Tags]              KOL-6919     dev      pos      tiki    system
    Tạo đơn hàng tiki trên posonline             ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}     seller_delivery      queueing
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng                                      ${order_sn}
    Xác nhận hết hàng đơn Tiki
    Kiểm tra đơn hàng không ở trong DS 'Chưa xử lý'        ${order_sn}
    [Teardown]    close all browsers

[Tiki] Xác nhận còn hàng hàng loạt đơn dropship Tiki
    [Documentation]     Tạo 2 Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing ". Check chọn 2 đơn hàng click "nhận đơn" hàng loạt, chọn còn hàng
    ...                 EXPECT: Xác nhận còn hàng thành công các đơn hàng chuyển từ tab "chưa xử lý" sang tab "đã xử lý"
    [Tags]              KOL-6976        dev      pos      tiki     system
    ${danh_sach_order_sn}      Tạo đơn hàng tiki và lấy danh sách mã đơn hàng     ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}     dropship      queueing
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Check chọn đơn hàng       ${danh_sach_order_sn}
    Xác nhận còn hàng hàng loạt đơn tiki        ${danh_sach_order_sn}
    Kiểm tra danh sách đơn hàng ở trong tab đã xử lý      ${danh_sach_order_sn}
    [Teardown]    close all browsers

[Tiki] Xác nhận hết hàng hàng loạt đơn dropship Tiki
    [Documentation]     Tạo 2 Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing ". Check chọn 2 đơn hàng click "nhận đơn" hàng loạt, chọn hết hàng
    ...                 EXPECT: Xác nhận hết hàng thành công các đơn hàng chuyển từ tab "chưa xử lý" sang tab "đã hủy"
    [Tags]              KOL-7006        dev      pos     tiki     system
    ${danh_sach_order_sn}      Tạo đơn hàng tiki và lấy danh sách mã đơn hàng     ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}     dropship      queueing
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Check chọn đơn hàng       ${danh_sach_order_sn}
    Xác nhận hết hàng hàng loạt đơn tiki      ${danh_sach_order_sn}
    # Kiểm tra danh sách đơn hàng ở trong tab 'Đơn hủy'     #posonline chưa làm đồng bộ đơn hủy tiki
    [Teardown]    close all browsers

[Tiki] Xác nhận còn hàng hàng loạt đơn seller_delivery Tiki
     [Documentation]     Tạo 2 Đơn hàng seller_delivery trên sàn TIKI có trạng thái "Statuses = queueing ". Check chọn 2 đơn hàng click "nhận đơn" hàng loạt, chọn còn hàng
    ...                  EXPECT: Xác nhận còn hàng thành công các đơn hàng chuyển từ tab "chưa xử lý" sang tab "đang giao"
    [Tags]               KOL-7003        dev      pos     tiki    system
      ${danh_sach_order_sn}      Tạo đơn hàng tiki và lấy danh sách mã đơn hàng     ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}     seller_delivery      queueing
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Check chọn đơn hàng       ${danh_sach_order_sn}
    Xác nhận còn hàng hàng loạt đơn tiki        ${danh_sach_order_sn}
    Kiểm tra danh sách đơn hàng ở trong tab đang giao      ${danh_sach_order_sn}
    [Teardown]    close all browsers

[Tiki] Tạo đơn hàng Tiki trạng thái picking đồng bộ về tab đã xử lý
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = picking "
    ...                EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý " và trạng thái đơn chưa sẵn sàng giao
    [Tags]             KOL-7014       dev      pos      tiki      system
    Tạo đơn hàng tiki trên posonline               ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      dropship       picking
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'                   ${order_sn}
    Kiểm tra trạng thái đơn là chưa sẵn sàng giao             ${order_sn}
    [Teardown]    close all browsers

[Tiki] Tạo đơn hàng Tiki trạng thái packaging đồng bộ về tab đã xử lý
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = packaging "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý " và trạng thái đơn chưa sẵn sàng giao
    [Tags]             KOL-7015       dev      pos     tiki     system
    Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      dropship       packaging
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'                   ${order_sn}
    Kiểm tra trạng thái đơn là chưa sẵn sàng giao             ${order_sn}
    [Teardown]    close all browsers

[Tiki] Tạo đơn hàng Tiki trạng thái finished_packing đồng bộ về tab đã xử lý
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = finished_packing "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý " và trạng thái đơn chưa sẵn sàng giao
    [Tags]             KOL-7016       dev      pos     tiki     system
    Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      dropship       finished_packing
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'                   ${order_sn}
    Kiểm tra trạng thái đơn là chưa sẵn sàng giao             ${order_sn}
    [Teardown]    close all browsers

*** Keywords ***
Tạo đơn hàng tiki trên posonline
    [Arguments]    ${input_shop_tiki}      ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_dat_hang}      ${fulfillment_type}       ${order_Status}
    ${info}     Tạo đơn hàng Tiki qua API POS OL         ${input_shop_tiki}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}     ${gia_san_pham}
    ...    ${so_luong_dat_hang}       ${fulfillment_type}       ${order_Status}
    ${order_sn}      get from dictionary                 ${info}       ma_dh_tiki
    set test variable                                    ${order_sn}         ${order_sn}
    log to console      ${order_sn}

Tạo đơn hàng tiki và lấy danh sách mã đơn hàng
     [Arguments]     ${input_shop_tiki}      ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_dat_hang}      ${fulfillment_type}       ${order_Status}
     @{danh_sach_order_sn}      Create list
     FOR    ${i}    IN RANGE    2
     ${info}     Tạo đơn hàng Tiki qua API POS OL         ${input_shop_tiki}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}     ${gia_san_pham}
     ...    ${so_luong_dat_hang}       ${fulfillment_type}       ${order_Status}
     ${order_sn}      get from dictionary                 ${info}       ma_dh_tiki
     append to list     ${danh_sach_order_sn}       ${order_sn}
     END
     log to console      ${danh_sach_order_sn}
     [Return]            ${danh_sach_order_sn}






