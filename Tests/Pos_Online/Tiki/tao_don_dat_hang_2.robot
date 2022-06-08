*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/da_xu_ly.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/dang_giao.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/da_giao.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/don_huy.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/tra_hang_hoan_tien.robot
Resource           ../../../Api/Pos_Online/api_tiki.robot
Resource           ../../../Api/api_tiki.robot
Resource           tao_don_dat_hang_1.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
@{ten_sp_tren_san_tiki}             SP test don POS OL TIKI chua xu ly
@{SKU_sp_tren_san_tiki}             TIKI001
@{so_luong_sp_tiki}                 1
@{gia_san_pham}                     50000

*** Test Cases ***
[Tiki] Tạo đơn hàng Tiki trạng thái ready_to_ship đồng bộ về tab đã xử lý
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = ready_to_ship "
    ...                EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý " và trạng thái đơn đã sẵn sàng giao
    [Tags]             KOL-7073     dev      pos     tiki     system
    Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      dropship       ready_to_ship
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc trạng thái giao hàng trên tab đã xủ lý                Đã sẵn sàng giao
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'                   ${order_sn}
    Kiểm tra trạng thái đơn là đã sẵn sàng giao               ${order_sn}
    [Teardown]     close all browsers

[Tiki] Sẵn sàng giao đơn hàng Tiki
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = packaging " .Thao tác sẵn sàng giao đơn hàng
    ...                EXPECT: Đơn hàng chuyển sang trạng thái đã sẵn sàng giao
    [Tags]             KOL-7089     dev      pos     tiki    system
    Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      dropship       packaging
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Tìm kiếm đơn hàng tab đã xử lý                ${order_sn}
    Thao tác sẵn sàng giao                        ${order_sn}
    Lọc trạng thái giao hàng trên tab đã xủ lý                Đã sẵn sàng giao
    Kiểm tra trạng thái đơn là đã sẵn sàng giao               ${order_sn}
    [Teardown]     close all browsers

[Tiki] In phiếu danh sách sản phẩm và nhãn vận chuyển đơn dropship
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = "packaging" .Thao tác in phiếu giao hàng, chọn in phiếu danh sách sản phẩm và nhãn vận chuyển
    ...                EXPECT:   in thành công đơn hàng chuyển sang trạng thái đã in phiếu giao
    [Tags]             KOL-7139     dev      pos     tiki     system
    Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      dropship       packaging
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Tìm kiếm đơn hàng tab đã xử lý                ${order_sn}
    Thao tác click in phiếu giao                  ${order_sn}
    Check thao tác in phiếu danh sách sản phẩm và in nhãn vận chuyển
    Kiểm tra kết quả in phiếu giao TIKI
    Kiểm tra trạng thái in là Đã in phiếu giao     Đã in phiếu giao      ${order_sn}
    [Teardown]     close all browsers

[Tiki] In phiếu danh sách sản phẩm đơn dropship
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = "packaging" .Thao tác in phiếu giao hàng, chọn in danh sách sản phẩm
    ...                EXPECT: in thành công đơn hàng chuyển sang trạng thái đã in phiếu giao
    [Tags]             KOL-7137     dev      pos     tiki     system
    Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      dropship       packaging
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Tìm kiếm đơn hàng tab đã xử lý                ${order_sn}
    Thao tác click in phiếu giao                  ${order_sn}
    Check thao tác in phiếu danh sách sản phẩm
    Kiểm tra kết quả in phiếu giao TIKI
    Kiểm tra trạng thái in là Đã in phiếu giao     Đã in phiếu giao      ${order_sn}
    [Teardown]     close all browsers

[Tiki] In nhãn vận chuyển đơn dropship
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = "packaging" .Thao tác in phiếu giao hàng, chọn in nhãn vận chuyển
    ...                EXPECT:   in thành công đơn hàng chuyển sang trạng thái đã in phiếu giao
    [Tags]             	KOL-7138     dev      pos     tiki      system
    Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      dropship       packaging
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Tìm kiếm đơn hàng tab đã xử lý                ${order_sn}
    Thao tác click in phiếu giao                  ${order_sn}
    Check thao tác in nhãn vận chuyển
    Kiểm tra kết quả in phiếu giao TIKI
    Kiểm tra trạng thái in là Đã in phiếu giao     Đã in phiếu giao      ${order_sn}
    [Teardown]     close all browsers

[Tiki] In phiếu giao hàng đơn seller_delivery
    [Documentation]    Tạo Đơn hàng mô hình seller_delivery trên sàn TIKI có trạng thái "Statuses = "packaging" .Thao tác in phiếu giao
    ...                EXPECT:   in thành công đơn hàng chuyển sang trạng thái đã in phiếu giao
    [Tags]             KOL-7140     dev      pos     tiki     system
    Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      seller_delivery       packaging
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Tìm kiếm đơn hàng tab đã xử lý                 ${order_sn}
    Thao tác click in phiếu giao                   ${order_sn}
    Kiểm tra kết quả in phiếu giao TIKI
    Kiểm tra trạng thái in là Đã in phiếu giao     Đã in phiếu giao      ${order_sn}
    [Teardown]     close all browsers

[Tiki] Tạo đơn hàng trạng thái shipping đồng bộ về tab đang giao Tiki
    [Documentation]   Tạo Đơn hàng mô hình seller_delivery trên sàn TIKI có trạng thái "Statuses = shipping  "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " Đang giao "
    [Tags]            KOL-7145    dev     pos      tiki     system
     Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      seller_delivery       shipping
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đang giao' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đang giao'       ${order_sn}
    [Teardown]     close all browsers

[Tiki] Tạo đơn hàng trạng thái handover_to_partner đồng bộ về tab đang giao Tiki
    [Documentation]   Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = handover_to_partner  "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " Đang giao "
    [Tags]            KOL-7146    dev    pos      tiki      system
     Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      dropship       handover_to_partner
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đang giao' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đang giao'       ${order_sn}
    [Teardown]     close all browsers

[Tiki] Tạo đơn hàng trạng thái delivered đồng bộ về tab đã giao Tiki
    [Documentation]   Tạo Đơn hàng mô hình seller_delivery trên sàn TIKI có trạng thái "Statuses = delivered  "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " Đã giao
    [Tags]            KOL-7143    dev    pos   tiki       system
     Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      seller_delivery       delivered
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã giao' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đã giao'        ${order_sn}
    [Teardown]     close all browsers

[Tiki] Tạo đơn hàng trạng thái complete đồng bộ về tab đã giao Tiki
    [Documentation]   Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = complete  "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " Đã giao
    [Tags]            KOL-7144    dev    pos     tiki     system
     Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_sp_tiki}      dropship        complete
    Đăng nhập quản lý trên Kiotviet                        ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã giao' Pos Online
    Kiểm tra đơn hàng ở trong DS 'Đã giao'        ${order_sn}
    [Teardown]     close all browsers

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