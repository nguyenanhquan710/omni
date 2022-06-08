*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/da_xu_ly.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/dang_giao.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/ban_hang_online.robot
Resource           ../../../Web/KiotViet/Thiet_Lap/quan_ly_nguoi_dung.robot
Resource           ../../../Api/Pos_Online/api_lazada.robot
Resource           ../../../Api/api_access.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
${lazada_api_shop_id_chi_nhanh_A}   1000009599
${button_ban_hang_online}       //a[text()='Bán hàng Online']
${popup_giai_phap_ban_hang}     //div[@class='k-widget k-window kv-window popup-kol-center popup-online-trial']
${button_tu_van_popup_qc}       //button[text()='Tôi cần tư vấn thêm']

*** Test Cases ***
[Lazada] Tạo đơn hàng trạng thái pending về màn hình Chưa xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái "pending"/"repacked"     EXPECT: Đơn hàng đồng bộ về trong DS " chưa xử lý "
    [Tags]      KOL-3842    dev    pos    system
    Tạo đơn đặt hàng sàn lazada trên KV pos             ${lazada_api_shop_id}       pending
    Đăng nhập quản lý trên Kiotviet                     ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'        ${order_id}
    [Teardown]    close all browsers

[Lazada] Tạo đơn hàng trạng thái repacked về màn hình Chưa xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái "pending"/"repacked"     EXPECT: Đơn hàng đồng bộ về trong DS " chưa xử lý "
    [Tags]    KOL-3843      dev    pos     system
    Tạo đơn đặt hàng sàn lazada trên KV pos             ${lazada_api_shop_id}       repacked
    Đăng nhập quản lý trên Kiotviet                     ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'        ${order_id}
    [Teardown]    close all browsers

[Lazada] Thay đổi trạng thái đơn hàng bằng cách đổi trạng thái đơn hàng trên sàn
    [Documentation]    Đơn hàng trong DS 'chưa xử lý' -> chuẩn bị hàng trên sàn (đổi trạng thái đơn hàng) -> đơn hàng ra khỏi DS 'chưa xử lý'
    [Tags]    KOL-3844      dev    pos     system
    Tạo đơn đặt hàng sàn lazada trên KV pos          ${lazada_api_shop_id}       repacked
    Đăng nhập quản lý trên Kiotviet                  ${web_url}    ${account}    ${password}
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'     ${order_id}
    Cập nhật trạng thái đơn hàng lazada              ${lazada_api_shop_id}     ${order_id}      packed
    Kiểm tra đơn hàng không ở trong DS 'Chưa xử lý'  ${order_id}
    [Teardown]     close all browsers

[Lazada] Kiểm tra nút 'Chuẩn bị hàng'
    [Documentation]    Chuẩn bị hàng -> đơn hàng chuyển từ tab 'chưa xử lý' sang tab 'đã xử lý'
    [Tags]    KOL-3845      dev    pos      system
    Tạo đơn đặt hàng sàn lazada trên KV pos          ${lazada_api_shop_id}       repacked
    Đăng nhập quản lý trên Kiotviet                  ${web_url}    ${account}    ${password}
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'     ${order_id}
    Chuẩn bị hàng lazada
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'          ${order_id}
    [Teardown]    close all browsers

[Lazada] Tạo đơn hàng Đã xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái packed/ready_to_ship     EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý "
    [Tags]      KOL-3846    dev    pos     system
    Tạo đơn đặt hàng sàn lazada trên KV pos     ${lazada_api_shop_id}       packed
    Đăng nhập quản lý trên Kiotviet             ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'     ${order_id}
    [Teardown]    close all browsers

[Lazada] Kiểm tra điều kiện đơn hàng ra khỏi danh sách Đã xử lý
    [Documentation]    Tạo đơn hàng có trạng thái "READ_TO_SHIP"   -> đổi trạng thái đơn hàng -> đơn hàng ra khỏi DS "Đã xử lý"
    [Tags]    KOL-3847      dev    pos     system
    Tạo đơn đặt hàng sàn lazada trên KV pos         ${lazada_api_shop_id}       ready_to_ship
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý      Đã sẵn sàng giao
    Kiểm tra đơn hàng đã ở trên trang               ${order_id}
    Cập nhật trạng thái đơn hàng lazada             ${lazada_api_shop_id}       ${order_id}        pending
    Kiểm tra đơn hàng không ở trong DS 'Đã xử lý'   ${order_id}
    [Teardown]    close all browsers


[Lazada] Kiểm tra số lượng của sản phẩm trong đơn hàng
    [Documentation]    Tạo đơn hàng với số lượng 2 có trạng thái "repacked"  -> hiển thị đúng số lượng như đơn trên sàn
    [Tags]    KOL-3848      dev    pos
    Tạo đơn đặt hàng sàn lazada trên KV pos                 ${lazada_api_shop_id}       repacked
    Đăng nhập quản lý trên Kiotviet                         ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'            ${order_id}
    Kiểm tra số lượng của sản phẩm trong đơn hàng lazada    ${order_id}
    [Teardown]     close all browsers

[Lazada] Kiểm tra cột ngày đặt hàng của đơn hàng
    [Documentation]    Tạo đơn hàng có trạng thái "repacked" -> kiểm tra ngày đặt hàng hiển thị đúng với thời gian đặt hàng trên sàn
    [Tags]    KOL-3849      dev    pos
    Tạo đơn đặt hàng sàn lazada trên KV pos     ${lazada_api_shop_id}       repacked
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'    ${order_id}
    Lấy chi tiết thông tin trạng thái đơn hàng lazada   ${order_id}
    Verify hiển thị đúng ngày đặt hàng của đơn hàng trên sàn lazada    ${created_at}
    [Teardown]     close all browsers

[Lazada] Kiểm tra cột tổng đơn hàng
    [Documentation]    Check cột tổng đơn hàng : Hiển thị đúng số tiền (99k) và phương thức thanh toán của đơn hàng là thanh toán khi nhận hàng
    [Tags]    KOL-3850      dev    pos
    Tạo đơn đặt hàng sàn lazada trên KV pos             ${lazada_api_shop_id}       repacked
    Đăng nhập quản lý trên Kiotviet                     ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng                                   ${order_id}
    Lấy chi tiết thông tin trạng thái đơn hàng lazada   ${order_id}
    Kiểm tra cột tổng đơn hàng                          ${order_id}
    [Teardown]    close all browsers

[Lazada] Kiểm tra cột vận chuyển khi gian hàng có bật các đơn vị vận chuyển
    [Documentation]     1: Tạo đơn hàng trên sàn có trackingcode
    ...                 2: Đơn vị vận chuyển là dropshipping
    [Tags]    KOL-3851      dev    pos
    Tạo đơn đặt hàng sàn lazada trên KV pos              ${lazada_api_shop_id}       repacked
    Đăng nhập quản lý trên Kiotviet                      ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Lấy chi tiết thông tin trạng thái đơn hàng lazada    ${order_id}
    Veriry hiển thị đúng đơn vị vận chuyển lazada        ${order_id}        ${get_shipping_carrier}
    [Teardown]    close all browsers

[Lazada] Kiểm tra phân quyền cho User xem được đơn hàng của 2 kết nối Lazada
    [Documentation]     User được phân quyền tại chi nhánh
    ...                 1: 2 kết nối shopee 1 và shopee 2 ; shopee 1 : chi nhánh 1 , Shopee2 : Chi  nhánh 2
    ...                 2: User A có quyền xem hóa đơn tại chi nhánh 1 + chi nhánh 2
    [Tags]     KOL-3852     dev    pos
    Tạo đơn đặt hàng sàn lazada trên KV pos     ${lazada_api_shop_id_chi_nhanh_A}       ready_to_ship
    Đăng nhập quản lý trên Kiotviet             ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý      Đã sẵn sàng giao
    Kiểm tra đơn hàng đã ở trên trang               ${order_id}
    Tạo đơn đặt hàng sàn lazada trên KV pos     ${lazada_api_shop_id}       ready_to_ship
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý      Đã sẵn sàng giao
    Kiểm tra đơn hàng đã ở trên trang               ${order_id}
    [Teardown]    close all browsers

[Lazada] Kiểm tra phân quyền cho User chỉ xem được đơn hàng của kết nối lazada 1
    [Documentation]     User được phân quyền tại chi nhánh
    ...                 1: 2 kết nối shop 1 và shop 2 ; shop 1 : chi nhánh 1 , Shop2 : Chi  nhánh 2
    ...                 2: User A có quyền xem hóa đơn tại chi nhánh 1
    [Tags]      KOL-3840        dev    pos
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       ready_to_ship
    Đăng nhập quản lý trên Kiotviet                             ${web_url}      ${account}    ${password}
    Tạo người dùng mới                                          Nguyễn Anh Quân          userTestA
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                      ${new_user}
    Click Phân Quyền
    Click phân quyền cho Giao dịch - Hóa đơn
    Tích chọn bật chức năng trong Giao dịch - Hóa đơn           Xem DS
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                     ${new_user}     ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý                  Đã sẵn sàng giao
    Kiểm tra đơn hàng đã ở trên trang                           ${order_id}
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id_chi_nhanh_A}       ready_to_ship
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý                  Đã sẵn sàng giao
    Kiểm tra đơn hàng không ở trên trang                        ${order_id}
    [Teardown]    close all browsers

[Lazada] Kiểm tra phân quyền cho User không xem được đơn hàng của 2 kết nối lazada
    [Documentation]     User được phân quyền tại chi nhánh
    ...                 1: 2 kết nối shopee 1 và shopee 2 ; shopee 1 : chi nhánh 1 , Shopee2 : Chi  nhánh 2
    ...                 2: User A ko có quyền xem hóa đơn
    [Tags]     KOL-3853     dev    pos
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}      ${account}    ${password}
    Tạo người dùng mới                                                      Nguyễn Anh Quân          userTestA
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                                  ${new_user}
    Click Phân Quyền
    Click phân quyền cho Giao dịch - Hóa đơn
    Tich chọn tắt chức năng trong Giao dịch - Hóa đơn                       Xem DS
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                                 ${new_user}     ${password}
    Kiểm tra phân quyền cho User không xem được đơn hàng của 2 kết nối lazada
    [Teardown]    close all browsers

[Lazada] Kiểm tra update phân quyền cho User xem được đơn hàng của 2 kết nối lazada
    [Documentation]     User được phân quyền tại chi nhánh
    ...                 1: 2 kết nối shop 1 và shop 2 ; shop 1 : chi nhánh 1 , Shop2 : Chi  nhánh 2
    ...                 2: User A có quyền xem hóa đơn tại chi nhánh 1
    ...                 3. update quyền cho user A xem hóa đơn tại chi nhánh 2
    [Tags]     KOL-3802     dev     pos
    Tạo đơn hàng lazada và chờ đến khi đơn hàng tạo thành công              ${lazada_api_shop_id}       ready_to_ship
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
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý                              Đã sẵn sàng giao
    Kiểm tra đơn hàng đã ở trên trang                                       ${order_id}
    Tạo đơn hàng lazada và chờ đến khi đơn hàng tạo thành công              ${lazada_api_shop_id_chi_nhanh_A}      ready_to_ship
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý                              Đã sẵn sàng giao
    Kiểm tra đơn hàng không ở trên trang                                    ${order_id}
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
    Tạo đơn hàng lazada và chờ đến khi đơn hàng tạo thành công              ${lazada_api_shop_id_chi_nhanh_A}      ready_to_ship
    Đăng nhập tài khoản mới                                                 ${new_user}     ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý                              Đã sẵn sàng giao
    Kiểm tra đơn hàng đã ở trên trang                                       ${order_id}
    [Teardown]    close all browsers
*** Keywords ***
Tạo đơn đặt hàng sàn lazada trên KV pos
    [Arguments]    ${shop_id}      ${order_status}
    ${info}     Tạo đơn hàng sàn Lazada Pos Online      ${shop_id}      ${order_status}
    ${order_id}     get from dictionary    ${info}     ma_dh_lazada
    set test variable    ${order_id}         ${order_id}
    log to console      ${order_id}

Tạo đơn hàng lazada và chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${shop_id}       ${order_status}
    ${check}    run keyword and return status    wait until keyword succeeds    ${retry}x       ${retry_interval}       Tạo đơn đặt hàng sàn lazada trên KV pos     ${shop_id}      ${order_status}
    run keyword if    '${check}'=='Fasle'       Fail    Không tạo đơn hàng thành công

Kiểm tra đơn hàng đã ở trên trang
    [Arguments]      ${ma_don_hang}
    FOR     ${i}    IN RANGE      4
        run keyword if      '${i}'!='0'    reload page
        ${check}    run keyword and return status      page should contain element      //span[contains(text(),'${ma_don_hang}')]
        exit for loop if     ${check}
        sleep      ${retry_interval}
        run keyword if      '${i}'=='3'    FAIL      '${ma_don_hang}' chưa tồn tại trên trang
    END

Kiểm tra đơn hàng không ở trên trang
    [Arguments]    ${ma_don_hang}
    page should not contain element      //span[contains(text(),'${ma_don_hang}')]



