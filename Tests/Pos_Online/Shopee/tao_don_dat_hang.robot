*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/ban_hang_online.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/da_xu_ly.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/dang_giao.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/da_giao.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/don_huy.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/tra_hang_hoan_tien.robot
Resource           ../../../Web/KiotViet/Thiet_Lap/quan_ly_nguoi_dung.robot
Resource           ../../../Api/Pos_Online/api_shopee.robot
Resource           ../../../Api/api_shopee.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
${ten_sp_tren_san_c1}           SP test don POS OL chua xu ly
@{SKU_sp_tren_san_c1}           POL014sg3gj23
@{list_so_luong_sp_c1}          1
@{list_gia_san_pham}            50000
@{list_ten_sp_tren_san}         Balo cho bé     Muối sấy Ngọc Yến           Nắp cốc silicon
@{list_SKU_sp_tren_san}         BALO            MSNY1                       SP003035
@{list_so_luong_sp_tren_san}    2               3                           4
@{list_gia_sp_tren_san}         10000           100000                      150000
${shopee_shop_chi_nhanh_A}      Platform SANDBOX 3218 156a2bd931afe97f20ba
${ten_sp_chi_nhanh_A}           Áo Phông TK
@{SKU_sp_chi_nhanh_A}           SP000044

*** Test Cases ***
[Shopee] Tạo đơn hàng Chưa xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái " READ_TO_SHIP "  (Chưa có tracking_no )    EXPECT: Đơn hàng  0001MH  đồmh bộ về trong DS " chưa xử lý "
    [Tags]      KOL-3857        dev    pos    system
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet             ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'       ${order_sn}
    [Teardown]    close all browsers

[Shopee] Đơn hàng có trạng thái UNPAID trên sàn không đồng bộ về DS "chưa xử lý"
    [Documentation]    Tạo đơn hàng trên sàn có trạng thái UNPAID (chưa cập nhật trạng thái)        EXPECT: Đơn hàng không đồng bộ về DS "chưa xử lý"
    [Tags]    KOL-3858      dev    pos
    Tạo đơn hàng có trạng thái UNPAID trên sàn Shopee Pos Online    ${shopee_shop}    ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}      ${account}      ${password}
    Kiểm tra đơn hàng không ở trong DS 'Chưa xử lý'                 ${order_sn}
    [Teardown]    close all browsers

[Shopee] Thay đổi trạng thái đơn hàng bằng cách hủy đơn hàng trên sàn shopee
    [Documentation]    Đơn hàng trong DS 'Chưa xử lý' -> Hủy đơn hàng trên sàn -> Đơn hàng ra khỏi DS 'Chưa xử lý'
    [Tags]    KOL-3859      dev    pos        system
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet             ${web_url}    ${account}    ${password}
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'      ${order_sn}
    Huỷ đơn hàng sàn shopee qua API              ${order_sn}     POL014sg3gj23
    Kiểm tra đơn hàng không ở trong DS 'Chưa xử lý'   ${order_sn}
    [Teardown]    close all browsers

[Shopee] Thay đổi trạng thái đơn hàng bằng cách đổi trạng thái đơn hàng trên sàn shopee
    [Documentation]    Đơn hàng trong DS 'chưa xử lý' -> chuẩn bị hàng trên sàn (đổi trạng thái đơn hàng) -> đơn hàng ra khỏi DS 'chưa xử lý'
    [Tags]    KOL-3860      dev    pos        system
    Tạo đơn đặt hàng sàn shopee trên KV pos          ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet                  ${web_url}    ${account}    ${password}
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'     ${order_sn}
    Thay đổi trạng thái đơn hàng trên sàn shopee     ${order_sn}      SHIPPED     ${shopee_shop}
    Kiểm tra đơn hàng không ở trong DS 'Chưa xử lý'  ${order_sn}
    [Teardown]     close all browsers

[Shopee] Kiểm tra nút 'Xác nhận đơn'
    [Documentation]    Chuẩn bị hàng -> đơn hàng chuyển từ tab 'chưa xử lý' sang tab 'đã xử lý'
    [Tags]    KOL-3861      dev    pos      system
    Tạo đơn đặt hàng sàn shopee trên KV pos         ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'    ${order_sn}
    Chuẩn bị hàng
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'         ${order_sn}
    [Teardown]    close all browsers

[Shopee] Kiểm tra nút 'Hủy đơn hàng'
    [Documentation]    Hủy đơn hàng -> đơn hàng ra khỏi DS 'chưa xử lý'-> hiển thị trong tab 'đã hủy' trên sàn shopee
    [Tags]    KOL-3862      dev    pos     system
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet             ${web_url}    ${account}    ${password}
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'     ${order_sn}
    Hủy đơn hàng                                     ${order_sn}
    Kiểm tra đơn hàng không ở trong DS 'Chưa xử lý'  ${order_sn}
    Kiểm tra đơn hàng đã được hủy trên sàn      ${order_sn}
    [Teardown]    close all browsers

[Shopee] Tạo đơn hàng Đã xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái " READ_TO_SHIP "  + có tracking_no     EXPECT: Đơn hàng  0001MH  đồmh bộ về trong DS " đã xử lý "
    [Tags]      KOL-3863        dev    pos    system
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'                   ${order_sn}
    [Teardown]    close all browsers

[Shopee] Tạo đơn hàng có 3 hàng hóa trên sàn
    [Documentation]    Tạo Đơn hàng có 3 hàng hóa trên sàn có trạng thái " READ_TO_SHIP "  + ko có tracking_no     EXPECT: Hiển thị ra danh sách 2 hàng và 'xem thêm' trong DS " chưa xử lý "
          ...          EXPECT: Hiển thị ra danh sách 2 hàng và 'xem thêm' trong DS " chưa xử lý "
          ...          Click vào xem thêm sẽ show ra hàng hóa còn lại
    [Tags]      KOL-3864        dev    pos
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${list_SKU_sp_tren_san}     ${list_so_luong_sp_tren_san}   ${list_gia_sp_tren_san}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet             ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Kiểm tra đơn hàng đã ở trên trang                           ${order_sn}
    Tìm kiếm đơn hàng                                           ${order_sn}
    Kiểm tra giao diện hiển thị ra danh sách 2 hàng và button xem thêm
    [Teardown]    close all browsers

[Shopee] Kiểm tra điều kiện đơn hàng ra khỏi danh sách "đã xử lý"
    [Documentation]    Tạo đơn hàng có trạng thái "READ_TO_SHIP"  + có tracking_no -> chuẩn bị hàng trên sàn (SHIPPED) -> đơn hàng ra khỏi DS "Đã xử lý"
    [Tags]    KOL-3865      dev    pos    system
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
    Kiểm tra đơn hàng không ở trong DS 'Đã xử lý'             ${order_sn}
    [Teardown]    close all browsers

[Shopee] Kiểm tra số lượng của sản phẩm trong đơn hàng
    [Documentation]    Tạo đơn hàng với số lượng 1 có trạng thái "READ_TO_SHIP"  + có tracking_no -> chuẩn bị hàng trên sàn (SHIPPED) -> hiển thị đúng số lượng như đơn trên sàn
    [Tags]    KOL-3866      dev    pos
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
    Đi đến trang 'Đang giao' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đang giao'                  ${order_sn}
    Verify hiển thị đúng số lượng của sản phẩm trong đơn hàng
    [Teardown]     close all browsers

[Shopee] Kiểm tra cột ngày đặt hàng của đơn hàng
    [Documentation]    Tạo đơn hàng với số lượng 1 có trạng thái "READ_TO_SHIP"  + có tracking_no
    [Tags]    KOL-3867      dev    pos
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
    Lấy chi tiết thông tin trạng thái đơn hàng                ${order_sn}
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Đi đến trang 'Đang giao' Pos Online
    Tìm kiếm đơn hàng                                         ${order_sn}
    Verify hiển thị đúng ngày đặt hàng của đơn hàng trên sàn  ${get_created_at}
    [Teardown]     close all browsers

[Shopee] Kiểm tra cột tổng đơn hàng
    [Documentation]    Tạo đơn hàng với số lượng 1 có trạng thái "READ_TO_SHIP"  + có tracking_no
    ...                Check cột tổng đơn hàng : Hiển thị đúng số tiền (50k) và phương thức thanh toán của đơn hàng là thanh toán khi nhận hàng
    [Tags]    KOL-3868      dev    pos
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Đi đến trang 'Đang giao' Pos Online
    Kiểm tra cột tổng đơn hàng                                ${order_sn}
    [Teardown]    close all browsers

[Shopee] Kiểm tra cột vận chuyển khi gian hàng có bật các đơn vị vận chuyển
    [Documentation]     1: Tạo đơn hàng có id: 0001MH trên sàn có trackingno
    ...                 2: Đơn vị vận chuyển là Shopee Express
    [Tags]    KOL-3869      dev    pos
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Lấy chi tiết thông tin trạng thái đơn hàng                ${order_sn}
    Veriry hiển thị đúng đơn vị vận chuyển và trackingNo      ${order_sn}
    [Teardown]    close all browsers

[Shopee] Kiểm tra phân quyền cho User xem được đơn hàng của 2 kết nối shopee
    [Documentation]     User được phân quyền tại chi nhánh
    ...                 1: 2 kết nối shopee 1 và shopee 2 ; shopee 1 : chi nhánh 1 , Shopee2 : Chi  nhánh 2
    ...                 2: User A có quyền xem hóa đơn tại chi nhánh 1 + chi nhánh 2
    [Tags]    KOL-3870      dev    pos     system
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý                              Đã sẵn sàng giao
    Kiểm tra đơn hàng đã ở trên trang                   ${order_sn}
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop_chi_nhanh_A}     ${SKU_sp_chi_nhanh_A}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý                              Đã sẵn sàng giao
    Kiểm tra đơn hàng đã ở trên trang                   ${order_sn}
    [Teardown]    close all browsers

[Shopee] Kiểm tra phân quyền cho User chỉ xem được đơn hàng của kết nối shopee 1
    [Documentation]     User được phân quyền tại chi nhánh
    ...                 1: 2 kết nối shopee 1 và shopee 2 ; shopee 1 : chi nhánh 1 , Shopee2 : Chi  nhánh 2
    ...                 2: User A có quyền xem hóa đơn tại chi nhánh 1
    [Tags]     KOL-3871     dev    pos    system
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet                           ${web_url}      ${account}    ${password}
    Tạo người dùng mới                                        Nguyễn Anh Quân          userTestA
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                    ${new_user}
    Click Phân Quyền
    Click phân quyền cho Giao dịch - Hóa đơn
    Tích chọn bật chức năng trong Giao dịch - Hóa đơn         Xem DS
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                   ${new_user}     ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'                   ${order_sn}
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop_chi_nhanh_A}     ${SKU_sp_chi_nhanh_A}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đi đến trang 'Đã xử lý' Pos Online
    Kiểm tra đơn hàng không ở trong DS 'Đã xử lý'             ${order_sn}
    [Teardown]    close all browsers

[Shopee] Kiểm tra phân quyền cho User không xem được đơn hàng của 2 kết nối shopee
    [Documentation]     User được phân quyền tại chi nhánh
    ...                 1: 2 kết nối shopee 1 và shopee 2 ; shopee 1 : chi nhánh 1 , Shopee2 : Chi  nhánh 2
    ...                 2: User A ko có quyền xem hóa đơn
    [Tags]     KOL-3872     dev    pos     system
    Đăng nhập quản lý trên Kiotviet                                        ${web_url}      ${account}    ${password}
    Tạo người dùng mới                                                     Nguyễn Anh Quân          userTestA
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                                 ${new_user}
    Click Phân Quyền
    Click phân quyền cho Giao dịch - Hóa đơn
    Tich chọn tắt chức năng trong Giao dịch - Hóa đơn                      Xem DS
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                                ${new_user}     ${password}
    Kiểm tra phân quyền cho User không xem được đơn hàng của 2 kết nối shopee
    [Teardown]    close all browsers

[Shopee] Kiểm tra update phân quyền cho User xem được đơn hàng của 2 kết nối shopee
    [Documentation]     User được phân quyền tại chi nhánh
    ...                 1: 2 kết nối shopee 1 và shopee 2 ; shopee 1 : chi nhánh 1 , Shopee2 : Chi  nhánh 2
    ...                 2: User A có quyền xem hóa đơn tại chi nhánh 1
    ...                 3. update quyền cho user A xem hóa đơn tại chi nhánh 2
    [Tags]     KOL-3873     dev    pos
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}      ${account}    ${password}
    Tạo người dùng mới                                                      Nguyễn Anh Quân          userTestA
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                                  ${new_user}
    Click Phân Quyền
    Click phân quyền cho Giao dịch - Hóa đơn
    Tích chọn bật chức năng trong Giao dịch - Hóa đơn                       Xem DS
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                                 ${new_user}     ${password}
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos                   ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý                              Đã sẵn sàng giao
    Kiểm tra đơn hàng đã ở trên trang                   ${order_sn}
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos                   ${shopee_shop_chi_nhanh_A}     ${SKU_sp_chi_nhanh_A}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý                              Đã sẵn sàng giao
    Kiểm tra đơn hàng đã ở trên trang                   ${order_sn}
    close all browsers
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}      ${account}    ${password}
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                                  ${new_user}
    Click Phân Quyền
    Wait Element And Click                                                  ${chi_nhanh_A}
    Wait Element And Click                                                  ${dropdown_list_vai_tro}
    wait until page finish loading
    wait element and click                                                  ${option_nhan_vien_thu_ngan}
    Click phân quyền cho Giao dịch - Hóa đơn
    Tích chọn bật chức năng trong Giao dịch - Hóa đơn                       Xem DS
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos                   ${shopee_shop_chi_nhanh_A}     ${SKU_sp_chi_nhanh_A}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập tài khoản mới                                                 ${new_user}     ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý                              Đã sẵn sàng giao
    Kiểm tra đơn hàng đã ở trên trang                   ${order_sn}
    [Teardown]    close all browsers

[Shopee] Test đơn hàng có trạng thái SHIPPED
    [Documentation]    Tạo 1 đơn hàng trạng thái READY_TO_SHIP -> Chuyển trạng thái "SHIPPED" -> Đơn hàng vào tab Đang giao
    [Tags]    KOL-3874      dev    pos      system
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Đi đến trang 'Đang giao' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đang giao'                  ${order_sn}
    Lấy chi tiết thông tin trạng thái đơn hàng                ${order_sn}
    Verify thông tin đơn hàng ở tab Đang giao                 ${order_sn}      ${get_shipping_carrier}     ${get_tracking_no}      ${get_item_name}
    [Teardown]    close all browsers

[Shopee] Test đơn hàng có trạng thái TO_CONFIRM
    [Documentation]    Tạo 1 đơn hàng trạng thái READY_TO_SHIP -> Chuyển trạng thái "TO_CONFIRM" -> Đơn hàng vào tab Đang giao
    [Tags]    KOL-3890      dev    pos      system
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    TO_CONFIRM_RECEIVE
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Đi đến trang 'Đang giao' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đang giao'                  ${order_sn}
    Lấy chi tiết thông tin trạng thái đơn hàng                ${order_sn}
    Verify thông tin đơn hàng ở tab Đang giao                 ${order_sn}     ${get_shipping_carrier}     ${get_tracking_no}      ${get_item_name}
    [Teardown]    close all browsers

[Shopee] Kiểm tra đơn hàng có trạng thái COMPLETE + LOGISTIC DELIVERY DONE
    [Documentation]    Tạo 1 đơn hàng trạng thái READY_TO_SHIP -> Chuyển trạng thái "SHIPPED" -> Chuyển trạng thái sang COMPLETE -> Đơn hàng ra khỏi tab Đang giao
    [Tags]    KOL-3875      dev    pos     system
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Đi đến trang 'Đang giao' Pos Online
    Tìm kiếm đơn hàng                                         ${order_sn}
    Cập nhật trạng thái đơn hàng                              ${order_sn}    COMPLETED
    Tạo thông tin giao hàng shopee logistics                  ${order_sn}     LOGISTICS_DELIVERY_DONE
    Post Webhook trạng thái đơn                               ${shopee_shop}     ${order_sn}     COMPLETED
    Kiểm tra đơn hàng ở trong DS 'Đã giao'                    ${order_sn}
    [Teardown]    close all browsers

[Shopee] Kiểm tra đơn hàng có trạng thái CANCELED + LOGISTIC DELIVERY FAILD
    [Documentation]    Tạo 1 đơn hàng trạng thái READY_TO_SHIP -> Chuyển trạng thái "SHIPPED" -> Chuyển trạng thái sang CANCELED -> Đơn hàng ra khỏi tab Đang giao
    [Tags]    KOL-3876      dev    pos       system
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Đi đến trang 'Đang giao' Pos Online
    Tìm kiếm đơn hàng                                         ${order_sn}
    Cập nhật trạng thái đơn hàng                              ${order_sn}    IN_CANCEL
    Tạo thông tin giao hàng shopee logistics                  ${order_sn}     LOGISTICS_DELIVERY_FAILED
    Kiểm tra đơn hàng ở trong DS 'Đơn hủy'                    ${order_sn}
    [Teardown]    close all browsers

[Shopee] Kiểm tra nút thông tin vận chuyển tab 'Đang giao'
    [Documentation]    Click vào thông tin vận chuyển -> Hiển thi ra thông tin vận chuyển trên sàn
    [Tags]    KOL-3877      dev    pos      system
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Đi đến trang 'Đang giao' Pos Online
    Lấy chi tiết thông tin trạng thái đơn hàng                ${order_sn}
    Kiểm tra nút thông tin vận chuyển tab 'Đang giao'         ${order_sn}     ${get_shipping_carrier}         ${get_tracking_no}
    [Teardown]    close all browsers

[Shopee] Test điều kiện vào màn hình 'Đơn Hủy' với đơn hàng không có trackingNo
    [Documentation]    Tạo đơn đặt hàng READY_TO_SHIP + không có trackingno -> Hủy đơn hàng trên sàn
    [Tags]    KOL-3878      dev    pos
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                ${order_sn}     IN_CANCEL
    Post Webhook trạng thái đơn                 ${shopee_shop}     ${order_sn}     IN_CANCEL
    Đăng nhập quản lý trên Kiotviet             ${web_url}    ${account}    ${password}
    Kiểm tra đơn hàng ở trong DS 'Đơn hủy'      ${order_sn}
    [Teardown]    close all browsers

[Shopee] Test điều kiện vào màn hình 'Đơn Hủy' với đơn hàng có trackingNo
    [Documentation]    Tạo đơn đặt hàng READY_TO_SHIP + có trackingno -> Hủy đơn hàng trên sàn
    [Tags]    KOL-3891      dev    pos
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}     IN_CANCEL
    Post Webhook trạng thái đơn                               ${shopee_shop}     ${order_sn}     IN_CANCEL
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Kiểm tra đơn hàng ở trong DS 'Đơn hủy'                    ${order_sn}
    [Teardown]    close all browsers

[Shopee] Test thao tác " Đồng ý " hủy đơn hàng trên POS Online
    [Documentation]    Tạo đơn đặt hàng READY_TO_SHIP + có trackingno -> Hủy đơn hàng trên sàn -> Đồng ý hủy
    [Tags]    KOL-3879      dev    pos       system
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}     IN_CANCEL
    Post Webhook trạng thái đơn                               ${shopee_shop}     ${order_sn}     IN_CANCEL
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Test thao tác " Đồng ý " hủy đơn hàng trên POS Online     ${order_sn}
    [Teardown]    close all browsers

[Shopee] Test thao tác không đồng ý hủy đơn hàng trên POS Online
    [Documentation]    Tạo đơn đặt hàng READY_TO_SHIP + có trackingno -> Hủy đơn hàng trên sàn -> không đồng ý hủy
    [Tags]    KOL-3880      dev    pos
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}     IN_CANCEL
    Post Webhook trạng thái đơn                               ${shopee_shop}     ${order_sn}     IN_CANCEL
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Test thao tác không đồng ý hủy đơn hàng trên POS Online   ${order_sn}
    [Teardown]    close all browsers

[Shopee] Test thao tác từ chối hủy đơn hàng không có trackingNo trên POS Online
    [Documentation]    Tạo đơn đặt hàng READY_TO_SHIP + ko có trackingno -> Hủy đơn hàng trên sàn -> từ chối hủy -> đơn hàng chuyển sang tab Chưa xử lý
    [Tags]    KOL-3881      dev    pos      system
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${list_SKU_sp_tren_san}     ${list_so_luong_sp_tren_san}   ${list_gia_sp_tren_san}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                ${order_sn}     IN_CANCEL
    Post Webhook trạng thái đơn                 ${shopee_shop}     ${order_sn}     IN_CANCEL
    Đăng nhập quản lý trên Kiotviet             ${web_url}    ${account}    ${password}
    Test thao tác từ chối hủy đơn hàng không có trackingNo trên POS Online      ${order_sn}
    [Teardown]    close all browsers

[Shopee] Test thao tác từ chối hủy đơn hàng có trackingNo trên POS Online
    [Documentation]    Tạo đơn đặt hàng READY_TO_SHIP + có trackingno -> Hủy đơn hàng trên sàn -> từ chối hủy -> đơn hàng chuyển sang tab Chưa xử lý
    [Tags]    KOL-3882      dev    pos
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}     IN_CANCEL
    Post Webhook trạng thái đơn                               ${shopee_shop}     ${order_sn}     IN_CANCEL
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Test thao tác từ chối hủy đơn hàng có trackingNo trên POS Online    ${order_sn}
    [Teardown]    close all browsers

[Shopee] Check phân quyền user có quyền xem tab 'trả hàng hoàn tiền'
    [Documentation]     đăng nhập user  có phân quyền Giao dịch > Trả hàng > Xem DS. => Hiên thị tab trả hàng / hoàn tiền
    [Tags]    KOL-3883      dev    pos
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến trang 'Dashboard Pos Online'
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage
    Check phân quyền user có quyền xem tab 'trả hàng hoàn tiền'
    [Teardown]    close all browsers

[Shopee] Check phân quyền user không có quyền xem tab 'trả hàng hoàn tiền'
    [Documentation]     đăng nhập user không có phân quyền Giao dịch > Trả hàng > Xem DS. => Không hiên thị tab trả hàng / hoàn tiền
    [Tags]    KOL-3884      dev    pos      system
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}      ${account}    ${password}
    Tạo người dùng mới                                                      Nguyễn Anh Quân          userTestA
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                                  ${new_user}
    Click Phân Quyền
    Click phân quyền cho Giao dịch - Trả hàng
    Tich chọn tắt chức năng trong Giao dịch - Trả hàng                      Xem DS
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                                 ${new_user}     ${password}
    Check phân quyền user không có quyền xem tab 'trả hàng hoàn tiền'
    [Teardown]    close all browsers

[Shopee] Check điều kiện hiển thị button xác nhận tab 'trả hàng hoàn tiền'
    [Documentation]     Đăng nhập user có quyền
    ...                 Giao dịch > Trả hàng > xem danh sách
    ...                 Giao dịch > Trả hàng > Thêm mới
    [Tags]    KOL-3885      dev    pos
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}      ${account}    ${password}
    Tạo người dùng mới                                                      Nguyễn Anh Quân          userTestA
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                                  ${new_user}
    Click Phân Quyền
    Click phân quyền cho Giao dịch - Trả hàng
    Tích chọn bật chức năng trong Giao dịch - Trả hàng                      Xem DS     Thêm mới
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                                 ${new_user}     ${password}
    Check điều kiện hiển thị button xác nhận tab 'trả hàng hoàn tiền'
    [Teardown]    close all browsers

[Shopee] Check điều kiện ẩn button xác nhận tab 'trả hàng hoàn tiền'
    [Documentation]     Đăng nhập user có quyền
    ...                 Giao dịch > Trả hàng > xem danh sách
    ...                 Đăng nhập user không có quyền
    ...                 Giao dịch > Trả hàng > Thêm mới
    [Tags]    KOL-3886          dev    pos     system
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}      ${account}    ${password}
    Tạo người dùng mới                                                      Nguyễn Anh Quân          userTestA
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                                  ${new_user}
    Click Phân Quyền
    Click phân quyền cho Giao dịch - Trả hàng
    Tích chọn bật chức năng trong Giao dịch - Trả hàng                      Xem DS
    Tich chọn tắt chức năng trong Giao dịch - Trả hàng                      Thêm mới
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                                 ${new_user}     ${password}
    Check điều kiện ẩn button xác nhận tab 'trả hàng hoàn tiền'
    [Teardown]    close all browsers

[shopee] Check tính năng xác nhận trong chi tiết đơn tab 'trả hàng hoàn tiền'
    [Documentation]    Click Xác nhận
    ...     "Click “Phản hồi” mở ra pop-up xác nhận yêu cầu chờ xử lý:
    ...     Title: Xác nhận yêu cầu trả hàng/hoàn tiền
    ...     Nội dung: Việc xác nhận yêu cầu của người mua có thể sẽ gây ảnh hưởng đến chỉ số Hiệu Quả Hoạt Động của shop. Bạn có chắc chắn muốn xác nhận?
    ...     Button : Hủy bỏ , xác nhận "
    [Tags]    KOL-3887      dev    pos     system
    Tạo đơn hàng return sàn Shopee Pos Online                               ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}     READY_TO_SHIP       ${shopee_api_partner_id}
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}      ${account}    ${password}
    Đi đến trang 'Trả hàng hoàn tiền' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Trả hàng hoàn tiền'                       ${return_sn}
    Check tính năng xác nhận trong chi tiết đơn tab 'trả hàng hoàn tiền'    ${return_sn}
    [Teardown]    close all browsers

[shopee] Check tính năng hủy bỏ yêu cầu trả hàng hoàn tiền
    [Documentation]    "1. click xác nhận
    ...                 2. click [Hủy bỏ] trong popup "
    ...                 Đóng pop-up, không xử lý gì thêm
    [Tags]    KOL-3892      dev    pos    system
    Tạo đơn hàng return sàn Shopee Pos Online           ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}     READY_TO_SHIP       ${shopee_api_partner_id}
    Đăng nhập quản lý trên Kiotviet                     ${web_url}      ${account}    ${password}
    Đi đến trang 'Trả hàng hoàn tiền' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Trả hàng hoàn tiền'   ${return_sn}
    Check tính năng hủy bỏ yêu cầu trả hàng hoàn tiền   ${return_sn}
    [Teardown]    close all browsers

*** Keywords ***
Tạo đơn đặt hàng sàn shopee trên KV pos
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${info}     Tạo đơn hàng sàn Shopee Pos Online      ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    tracking_No=${EMPTY}
    ${order_sn}     get from dictionary                 ${info}     ma_dh_shopee
    set test variable                                   ${order_sn}         ${order_sn}
    log to console      ${order_sn}

Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${info}     Tạo đơn hàng sàn Shopee Pos Online      ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    123456
    ${order_sn}     get from dictionary                 ${info}     ma_dh_shopee
    set test variable                                   ${order_sn}         ${order_sn}

Thay đổi trạng thái đơn hàng trên sàn shopee
    [Arguments]    ${order_sn}      ${order_Status}     ${shopee_shop}
    Cập nhật trạng thái đơn hàng    ${order_sn}    ${order_Status}
    Post Webhook trạng thái đơn     ${shopee_shop}     ${order_sn}     ${order_Status}

Kiểm tra đơn hàng đã được hủy trên sàn
    [Arguments]    ${order_sn}
    Lấy chi tiết thông tin trạng thái đơn hàng      ${order_sn}
    should be equal                                 ${get_order_status}          CANCELLED

Kiểm tra đơn hàng đã ở trên trang
    [Arguments]      ${ma_don_hang}
    FOR     ${i}    IN RANGE      4
        run keyword if      '${i}'!='0'    reload page
        ${check}    run keyword and return status      page should not contain element      //span[contains(text(),'${ma_don_hang}')]
        exit for loop if     ${check}
        sleep      5s
        run keyword if      '${i}'=='3'    FAIL      '${ma_don_hang}' chưa tồn tại trên trang
    END
