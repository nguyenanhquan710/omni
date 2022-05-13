*** Settings ***
Resource              ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource              ../../../../../Web/KiotViet/dang_nhap.robot
Resource              ../../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource              ../../../../../Api/api_hanghoa.robot
Resource              ../../../../../Api/api_shopee.robot
Resource              ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource              ../../../../../Api/api_access.robot
Resource              ../../../../../Api/api_mhbh_dathang.robot
Resource              ../../../../../Common/Lib/common_keywords.robot
Resource              ../../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Resource              ../../../../../Web/KiotViet/Thiet_Lap/lich_su_thao_tac.robot
Resource              ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
Test Setup            Check test run condition

*** Variables ***
#case đơn đặt hàng
@{list_ma_SKU_hang_hoa_tren_san}                                oderInvoces47885
@{list_ten_hang_hoa_tren_san}                                   auto đồng bộ đơn hàng lỗi cho case oder invoce
@{list_ten_san_pham_tren_KV}                                    auto sp KV đồng bộ đơn hàng lỗi cho case oder invoce
@{list_so_luong_san_pham}                                       5
@{list_don_gia_san_pham}                                        10000
@{tong_tien_hang}                                               50000
@{list_so_luong_san_pham_qua_muc_ton}                           20
#case hoá đơn lỗi
@{list_ma_SKU_hang_hoa_tren_san_lodate}                         MK1101
@{list_ten_hang_hoa_tren_san_lodate}                            hàng thêm mới sốp pi
@{list_ten_san_pham_tren_KV_lodate}                             Auto lodate tạo hoá đơn lỗi 47891d
@{list_ma_hang_tren_kv_lodate}                                  lodateInvoices47884a
@{list_so_luong_san_pham_lodate}                                2
@{list_don_gia_san_pham_lodate}                                 8000
@{tong_tien_hang_lodate}                                        16000
@{list_so_luong_san_pham_qua_muc_ton_lodate}                    10
#case tự động xác nhận đơn đã chuyển hoàn
@{list_ma_SKU_hang_hoa_tren_san_case_XNCH}                      SKU94410283
@{list_ten_hang_hoa_tren_san_case_XNCH}                         Tất Da Chân Ngắn Cổ Cực Xinh 94410283
@{list_ten_san_pham_tren_KV_case_XNCH}                          tự động xác nhận đơn đã chuyển hoàn auto case 124
@{list_ma_hang_tren_kv_case_XNCH}                               autoXNdonChuyenHoan123
@{list_so_luong_san_pham_case_XNCH}                             1
@{list_don_gia_san_pham_case_XNCH}                              10000
@{tong_tien_hang_case_XNCH}                                     10000
# case tạo đơn đặt hàng imie
${ten_san_pham_tren_san_case_Imei_error}                        Hàng test đẩy sp
@{list_sku_san_pham_tren_san_case_Imei_error}                   abc
@{list_ten_san_pham_tren_kv_case_Imei_error}                    shopee tạo đơn đặt hàng lỗi với hàng Imei
@{list_ma_hang_tren_kv_case_Imei_error}                         shopeeImeiErorr478
@{list_so_luong_san_pham_Imei_error}                            1
@{list_don_gia_san_pham_Imei_error}                             22000
@{list_giam_gia_san_pham_case_Imei_error}                       0

*** Test Cases ***
[Shopee] Đồng bộ đơn đặt hàng lỗi khi chưa liên kết hàng hoá giữa sàn và KV của hàng Imei
    [Documentation]    CASE hàng hóa trên sàn chưa liên kết với hàng hoá ở KV
    [Tags]    omni        KOL-1674   shopee   system   dev
    [Setup]      run keyword and ignore error    Tạo Imei ngẫu nhiên cho Hàng hoá Imei qua API      shopeeImeiErorr478     50
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                      ${ten_san_pham_tren_san_case_Imei_error}
    Tạo đơn đặt hàng trên sàn shopee                                            ${shopee_shop}     ${list_sku_san_pham_tren_san_case_Imei_error}
                                                                                ...    ${list_so_luong_san_pham_Imei_error}    ${list_don_gia_san_pham_Imei_error}    don_hang=ma_dh_kv
    Đi đến trang 'đặt hàng'
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                               ${ma_dh_kv}
    Kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo      Hàng hóa - Item variation name (${get_item_id}) chưa liên kết với hàng hóa nào trên KiotViet;
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Đi đến 'Thiết lập cửa hàng'
    Tìm kiếm hàng hoá trên sàn tmdt                                             Shopee    ${shopee_shop}    ${ten_san_pham_tren_san_case_Imei_error}
    Liên kết tay sản phẩm trên sàn với sản phẩm KV                              ${ten_san_pham_tren_san_case_Imei_error}     ${list_ten_san_pham_tren_kv_case_Imei_error}[0]
    Đóng menu danh sách hàng liên kết
    Đi đến trang 'đặt hàng'
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                               ${ma_dh_kv}
    Click đồng bộ đơn hàng lỗi
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm kiếm đơn hàng theo mã phiếu đặt                                         ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng trên Kiotviet                                   ${list_ma_hang_tren_kv_case_Imei_error}    ${list_ten_san_pham_tren_kv_case_Imei_error}
                                                                                ...    ${list_so_luong_san_pham_Imei_error}    ${list_don_gia_san_pham_Imei_error}    ${list_giam_gia_san_pham_case_Imei_error}
                                                                                ...    ${list_don_gia_san_pham_Imei_error}    ${list_don_gia_san_pham_Imei_error}
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND
#    ...     Xoá liên kết hàng hoá    ${ten_san_pham_tren_san_case_Imei_error}
#    ...     AND
#    ...     Delete order frm Order code    ${ma_dh_kv}
#    ...     AND
    ...     close all browsers

[Shopee] Đồng bộ đơn đặt hàng lỗi khi chưa liên kết hàng hoá giữa sàn và KV của hàng Lodate
    [Documentation]    CASE hàng hóa trên sàn chưa liên kết với hàng hoá ở KV
    [Tags]    omni         KOL-1675   oder_error_case_1   shopee  system    dev
    Đăng nhập quản lý trên Kiotviet                                                     ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                            Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                              ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                              ${list_ten_hang_hoa_tren_san_lodate}[0]
    Tạo đơn đặt hàng trên sàn shopee                                                    ${shopee_shop}     ${list_ma_SKU_hang_hoa_tren_san_lodate}     ${list_so_luong_san_pham_lodate}
                                                                                        ...    ${list_don_gia_san_pham_lodate}    don_hang=ma_dh_kv
    Đi đến trang 'đặt hàng'
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                       ${ma_dh_kv}
    Kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo      Hàng hóa - Item variation name (${get_item_id}) chưa liên kết với hàng hóa nào trên KiotViet;
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Đi đến 'Thiết lập cửa hàng'
    Tìm kiếm hàng hoá trên sàn tmdt                                                     Shopee    ${shopee_shop}    ${list_ten_hang_hoa_tren_san_lodate}[0]
    Liên kết tay sản phẩm trên sàn với sản phẩm KV                                      ${list_ten_hang_hoa_tren_san_lodate}[0]    ${list_ten_san_pham_tren_KV_lodate}[0]
    Đóng menu danh sách hàng liên kết
    Đi đến trang 'đặt hàng'
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                       ${ma_dh_kv}
    Click đồng bộ đơn hàng lỗi
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm kiếm đơn hàng theo mã phiếu đặt                                                 ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng trên Kiotviet                                           ${list_ma_hang_tren_kv_lodate}    ${list_ten_san_pham_tren_KV_lodate}
                                                                                        ...    ${list_so_luong_san_pham_lodate}    ${list_don_gia_san_pham_lodate}    0
                                                                                        ...    ${list_don_gia_san_pham_lodate}    ${tong_tien_hang_lodate}
    [Teardown]    Run keywords    Log skip test condition
#    ...     AND    Xoá liên kết hàng hoá    ${list_ten_hang_hoa_tren_san_lodate}[0]
#    ...     AND    Delete order frm Order code    ${ma_dh_kv}
    ...     AND    close all browsers

[Shopee] Đồng bộ đơn đặt hàng lỗi khi không đủ tồn cho hàng hoá thường
    [Documentation]    Đồng bộ lại từng đơn (đồng bộ  pass). Trường hợp không đủ tồn kho, tăng tồn kho và đồng bộ thành công
    ...     Skip do lỗi đồng bộ k đủ tồn
    [Tags]    omni        KOL-1676   shopee      skip
    Đăng nhập quản lý trên Kiotviet                                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                       ${list_ten_hang_hoa_tren_san}    ${list_ten_san_pham_tren_KV}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                                  ${list_ten_san_pham_tren_KV}[0]
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho                                                        0
    Tạo đơn đặt hàng trên sàn shopee                                                ${shopee_shop}     ${list_ma_SKU_hang_hoa_tren_san}
                                                                                    ...    ${list_so_luong_san_pham}    ${list_don_gia_san_pham}    don_hang=ma_dh_kv
    Đi đến trang 'đặt hàng'
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv}
    kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo     ${list_ten_san_pham_tren_KV}[0]: Đặt hàng quá số lượng cho phép
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                                  ${list_ten_san_pham_tren_KV}[0]
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho                                                        1000
    Đi đến trang 'đặt hàng'
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv}
    Click đồng bộ đơn hàng lỗi
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm kiếm đơn hàng theo mã phiếu đặt                                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng trên Kiotviet                                       ${list_ma_SKU_hang_hoa_tren_san}    ${list_ten_san_pham_tren_KV}
                                                                                    ...    ${list_so_luong_san_pham}    ${list_don_gia_san_pham}    0
                                                                                    ...    ${list_don_gia_san_pham}    ${tong_tien_hang}
    [Teardown]    Run keywords
    ...     Log skip test condition
#    ...     AND
#    ...     Delete order frm Order code       ${ma_dh_kv}
    ...     AND
    ...     close all browsers

[Shopee] Đồng bộ tất cả đơn đặt hàng khi không đủ tồn cho cho hàng hoá thường
    [Documentation]    Đồng bộ lại từng đơn (đồng bộ  pass). Trường hợp không đủ tồn kho, tăng tồn kho và đồng bộ thành công
    ...     Skip do lỗi đồng bộ k đủ tồn
    [Tags]    omni        KOL-1677    quick   shopee   skip
    Đăng nhập quản lý trên Kiotviet                                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                       ${list_ten_hang_hoa_tren_san}    ${list_ten_san_pham_tren_KV}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                                  ${list_ten_san_pham_tren_KV}[0]
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho                                                        0
    Tạo đơn đặt hàng trên sàn shopee                                                ${shopee_shop}     ${list_ma_SKU_hang_hoa_tren_san}
                                                                                    ...    ${list_so_luong_san_pham}    ${list_don_gia_san_pham}    don_hang=ma_dh_kv_1
    Đi đến trang 'đặt hàng'
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv_1}
    Kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo     ${list_ten_san_pham_tren_KV}[0]: Đặt hàng quá số lượng cho phép
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tạo đơn đặt hàng trên sàn shopee                                                ${shopee_shop}     ${list_ma_SKU_hang_hoa_tren_san}
                                                                                    ...    ${list_so_luong_san_pham_qua_muc_ton}    ${list_don_gia_san_pham}    don_hang=ma_dh_kv_2
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv_2}
    kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo     ${list_ten_san_pham_tren_KV}[0]: Đặt hàng quá số lượng cho phép
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                                  ${list_ten_san_pham_tren_KV}[0]
    Tính số lượng đặt hàng                                                           10
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho                                                        ${so_luong}     #đơn 1 đặt 5, đơn 2 đặt 20, tồn kho 10 sẽ đồng bộ được đơn 1, đơn 2 lỗi
    Đi đến trang 'đặt hàng'
    Mở popup sync đơn hàng tiki, lazada, shopee, sendo
    Tìm đơn đặt hàng lỗi theo tên hoặc mã hàng hoá                                  ${list_ma_SKU_hang_hoa_tren_san}[0]
    Click đồng bộ tất cả đơn hàng
    Đóng popup sync đơn hàng tiki, lazada, shopee, sendo
    #tìm kiếm đơn hàng thành công đơn 1
    Tìm kiếm đơn hàng theo mã phiếu đặt                                             ${ma_dh_kv_1}
    Kiểm tra giá trị mã đặt hàng                                                    ${ma_dh_kv_1}
    Kiểm tra tổng số lượng của đơn hàng                                             ${list_so_luong_san_pham}[0]
    #đơn 2 vẫn nằm trong danh sách lỗi vì không đủ tồn
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv_2}
    Kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo     ${list_ten_san_pham_tren_KV}[0]: Đặt hàng quá số lượng cho phép
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    [Teardown]    Run keywords
    ...     Log skip test condition
#    ...     AND
#    ...     Delete order frm Order code       ${ma_dh_kv_1}
    ...     AND
    ...     close all browsers

[Shopee] Đồng bộ tất cả hoá đơn khi không đủ tồn cho cho hàng hoá lô date
    [Documentation]    Đồng bộ lại từng đơn (đồng bộ  pass). Trường hợp không đủ tồn kho, tăng tồn kho và đồng bộ thành công
    [Tags]    omni        KOL-1678    shopee   quick    #system    dev
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Click tắt chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                   ${list_ten_hang_hoa_tren_san_lodate}    ${list_ten_san_pham_tren_KV_lodate}
    Tạo đơn đặt hàng trên sàn shopee                                            ${shopee_shop}     ${list_ma_SKU_hang_hoa_tren_san_lodate}
                                                                                ...    ${list_so_luong_san_pham_lodate}    ${list_don_gia_san_pham_lodate}    don_hang=ma_dh_kv_1
    Chờ đến khi đơn hàng tạo thành công                                         ${ma_dh_kv_1}
    Chuyển trạng thái đơn hàng                                                  ${shopee_shop}    ${ma_dh}    READY_TO_SHIP    LOGISTICS_REQUEST_CREATED
    Đi đến trang 'hoá đơn'
    Tạo mã hoá đơn theo mã đơn hàng                                             ${ma_dh_kv_1}    ma_hd_kv_1
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                     ${ma_hd_kv_1}
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tạo đơn đặt hàng trên sàn shopee                                            ${shopee_shop}     ${list_ma_SKU_hang_hoa_tren_san_lodate}
                                                                                ...    ${list_so_luong_san_pham_lodate}    ${list_don_gia_san_pham_lodate}    don_hang=ma_dh_kv_2
    Chờ đến khi đơn hàng tạo thành công                                         ${ma_dh_kv_2}
    Chuyển trạng thái đơn hàng                                                  ${shopee_shop}    ${ma_dh}    READY_TO_SHIP    LOGISTICS_REQUEST_CREATED
    Đi đến trang 'hoá đơn'
    Tạo mã hoá đơn theo mã đơn hàng                                             ${ma_dh_kv_2}    ma_hd_kv_2
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                     ${ma_hd_kv_2}
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Mở popup sync đơn hàng tiki, lazada, shopee, sendo
    Tìm hoá đơn lỗi theo tên hoặc mã hàng hoá                                   ${list_ma_SKU_hang_hoa_tren_san_lodate}[0]
    Lấy tên mã đơn hàng (hoá đơn) đầu tiên trong danh sách đơn lỗi
    Lấy tên mã đơn hàng (hoá đơn) thứ hai trong danh sách đơn lỗi
    Chọn lô trên popup Sync Tiki, Lazada, Shopee, Sendo                         2
    click đồng bộ tất cả đơn hàng
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    #đơn đầu tiên đã chọn lô sẽ đồng bộ thành công, đơn 2 vẫn nằm trong danh sách lỗi
    Tìm kiếm hoá đơn trên trang 'Hoá đơn'                                       ${ma_dh_kv_loi_1}
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                     ${ma_dh_kv_loi_2}
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    close all browsers
    [Teardown]    Run keywords
    ...     Log skip test condition
#    ...     AND
#    ...     Delete order frm Order code       ${ma_dh_kv_1}
    ...     AND
    ...     close all browsers

[Shopee] Không tự động xác nhận vân đơn đã chuyển hoàn
    [Documentation]    Không Tick chọn tự động xác nhận vận đơn đã chuyển hoàn
    [Tags]    omni        KOL-1679    quick       shopee    system    dev
    Đăng nhập quản lý trên Kiotviet                                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Click tắt chức năng 'Xác nhận vận đơn chuyển hoàn'
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                       ${list_ten_hang_hoa_tren_san_case_XNCH}    ${list_ten_san_pham_tren_KV_case_XNCH}
    Tạo đơn đặt hàng trên sàn shopee                                                ${shopee_shop}     ${list_ma_SKU_hang_hoa_tren_san_case_XNCH}
                                                                                    ...    ${list_so_luong_san_pham_case_XNCH}    ${list_don_gia_san_pham_case_XNCH}    don_hang=ma_dh_kv
    Chờ đến khi đơn hàng tạo thành công                                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                                      ${shopee_shop}    ${ma_dh}    READY_TO_SHIP    LOGISTICS_REQUEST_CREATED
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Chờ xử lý
    Kiểm tra trạng thái đơn hàng                                                    Đang xử lý
    Kiểm tra trạng thái giao trên hóa đơn                                           Chờ xử lý
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}       SHIPPED             LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang giao hàng
    Kiểm tra trạng thái giao trên hóa đơn                                           Đang giao hàng
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}       TO_CONFIRM_RECEIVE  LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang giao hàng
    Kiểm tra trạng thái giao trên hóa đơn                                           Đang giao hàng
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}      CANCELLED    LOGISTICS_DELIVERY_FAILED
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đã chuyển hoàn
    Kiểm tra trạng thái đơn hàng                                                    Hoàn thành
    Kiểm tra trạng thái giao trên hóa đơn                                           Đã chuyển hoàn
    Kiểm tra mã chuyển hoàn trên hoá đơn Shopee                                     ${ma_dh}
    Kiểm tra thông tin hoá đơn trên Kiotviet                                        ${list_ma_hang_tren_kv_case_XNCH}    ${list_ten_san_pham_tren_KV_case_XNCH}
                                                                                    ...    ${list_so_luong_san_pham_case_XNCH}    ${list_don_gia_san_pham_case_XNCH}    0
                                                                                    ...    ${tong_tien_hang_case_XNCH}    ${tong_tien_hang_case_XNCH}
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND
#    ...     Teardown cho Tạo đơn hàng và Hoá đơn    ${ma_hd_kv}    ${ma_dh_kv}
    ...     close all browsers

*** Keywords ***
Liên kết tay sản phẩm trên sàn với sản phẩm KV
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_kv}
    Wait Element And Click    ${textbox_chon_hang_lien_ket}
    wait element and input text    ${input_chon_hang_lien_ket}    ${ten_san_pham_kv}
    wait until page finish loading
    press keys    ${input_chon_hang_lien_ket}    ENTER
    wait until page finish loading

Tìm kiếm đơn đặt hàng trên danh sách đồng bộ đơn lỗi Tiki, Lazada, Shopee, Sendo
    [Arguments]    ${ma_dh_kv}    ${item_id}
    FOR    ${i}    IN RANGE    ${retry}
        sleep    ${retry_interval}
        run keyword and ignore error    Tìm kiếm đơn đặt hàng lỗi theo mã đặt hàng    ${ma_dh_kv}
        ${chk}    run keyword and return status    wait until element is enabled     ${xpath_results_search}
        ${results}    run keyword if    '${chk}'=='True'     get text    ${xpath_results_search}
        ${check}    run keyword and return status    should contains      ${results}     Hàng hóa (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;    ${ma_dh_kv}
        exit for loop if   '${check}'=='True'

    END
    run keyword if    '${check}'=='False'    Fail    Không tìm thấy đơn đặt hàng trên danh sách đồng bộ đơn lỗi Tiki, Lazada, Shopee, Sendo

Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV
    [Arguments]    ${ten_san_pham_tren_san}
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Shopee     ${shopee_shop}    ${ten_san_pham_tren_san}
    ${check}    run keyword and return status    should contain     ${check_text}    Chọn hàng liên kết
    run keyword if     '${check}'=='False'    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    Đóng menu danh sách hàng liên kết

Bật lại chức năng tự động chọn click đã chuyển hoàn
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Click bật chức năng 'Xác nhận vận đơn chuyển hoàn'
    Lưu cấu hình cập nhật kết nối sàn giao dịch

Thay đổi trạng thái hóa đơn
    [Arguments]     ${shopee_shop}  ${input_ma_dh}  ${input_order_status}  ${logistics_status}
    Update logistics status Shopee thr API          ${input_ma_dh}    ${input_order_status}  ${logistics_status}

Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        Đi đến trang 'hoá đơn'
        Filter hóa đơn có trạng thái không giao được
        Filter hóa đơn có trạng thái đã hủy
        run keyword and ignore error    Tìm kiếm hóa đơn theo mã hóa đơn    ${ma_hd_kv}
        ${status}    ${result}  run keyword and ignore error    Kiểm tra trạng thái giao trên hóa đơn     ${trang_thai}
        exit for loop if    '${status}'=='PASS'
    END
    run keyword if    '${status}'=='FAIL'    fail    Hóa đơn không thay đổi trạng thái

Lấy tên mã đơn hàng (hoá đơn) thứ hai trong danh sách đơn lỗi
    ${ma_dh_kv_loi_2}    wait element and get text    (${label_ma_don_hang_loi})[2]
    set test variable    ${ma_dh_kv_loi_2}    ${ma_dh_kv_loi_2}

Lấy tên mã đơn hàng (hoá đơn) đầu tiên trong danh sách đơn lỗi
    ${ma_dh_kv_loi_1}    wait element and get text    (${label_ma_don_hang_loi})[1]
    set test variable    ${ma_dh_kv_loi_1}    ${ma_dh_kv_loi_1}

Tạo mã hoá đơn theo mã đơn hàng
    [Arguments]    ${ma_dh_kv}    ${hoa_don}=hoa_don
    ${ma_hd_kv}    replace string using regexp    ${ma_dh_kv}    DHSPE_    HDSPE_
    set test variable   ${${hoa_don}}      ${ma_hd_kv}

Tìm hoá đơn lỗi trên popup Sync hoá đơn
    [Arguments]    ${invoice_code}
    wait until keyword succeeds    3x    2s    Mở popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    FOR    ${i}    IN RANGE    ${retry}
        sleep    ${retry_interval}
        ${check}    run keyword and return status    Tìm hoá đơn lỗi theo mã hoá đơn    ${invoice_code}
        exit for loop if    ${check}
    END
    run keyword if    '${check}'=='False'    Fail    KHông tìm thấy hoá đơn lỗi trên popup sync hoá đơn

Kiểm tra thông tin hoá đơn trên Kiotviet
    [Arguments]    ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}     ${list_so_luong_san_pham}     ${list_don_gia_san_pham}    ${list_giam_gia_san_pham}
    ...     ${list_gia_ban_san_pham}     ${list_thanh_tien}
    ${giam_gia}    evaluate    0
    ${tong_so_luong}    evaluate    0
    ${tong_tien_hang}   evaluate    0
    ${length}   get length    ${list_so_luong_san_pham}
    FOR    ${index}    IN RANGE    ${length}
        ${tong_so_luong}    evaluate    ${tong_so_luong}+${list_so_luong_san_pham[${index}]}
        ${tong_tien_hang}   evaluate    ${tong_tien_hang}+${list_gia_ban_san_pham[${index}]}*${list_so_luong_san_pham[${index}]}
    END
    ${tong_cong}        evaluate    ${tong_tien_hang}-${giam_gia}
    Kiểm tra giá trị mã đặt hàng trên hóa đơn                    ${ma_dh_kv}
    Kiểm tra giá trị tên khách hàng trên hóa đơn                 ${ma_kh}
    Kiểm tra giá trị người nhận trên hóa đơn                     ${ten_kh}
    Kiểm tra giá trị điện thoại trên hóa đơn                     ${dien_thoai}
    Kiểm tra giá trị địa chỉ trên hóa đơn                        ${dia_chi}
    Kiểm tra giá trị khu vực trên hóa đơn                        ${dia_chi}
    Kiểm tra giá trị phường xã trên hóa đơn                      ${phuong_xa}
    Kiểm tra danh sách hàng hóa trong đơn hàng trên hóa đơn
    ...     ${list_ma_hang_tren_kv}
    ...     ${list_ten_san_pham_tren_kv}
    ...     ${list_so_luong_san_pham}
    ...     ${list_don_gia_san_pham}
    ...     ${list_giam_gia_san_pham}
    ...     ${list_gia_ban_san_pham}
    ...     ${list_thanh_tien}
    Kiểm tra tổng số lượng của đơn hàng trên hóa đơn             ${tong_so_luong}
    Kiểm tra tổng tiền hàng của đơn hàng trên hóa đơn            ${tong_tien_hang}
    Kiểm tra giảm giá của đơn hàng trên hóa đơn                  ${giam_gia}
    Kiểm tra tổng giá của đơn hàng trên hóa đơn                  ${tong_cong}
    Kiểm tra số tiền khách đã trả của đơn hàng trên hóa đơn      0

Kiểm tra thông tin đơn hàng trên Kiotviet
    [Arguments]    ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    ${list_so_luong_san_pham}    ${list_don_gia_san_pham}
    ...    ${list_giam_gia_san_pham}    ${list_gia_ban_san_pham}    ${list_thanh_tien}    ${giam_gia}=0    ${trang_thai}=Phiếu tạm
    ${tong_so_luong}    evaluate    0
    ${tong_tien_hang}   evaluate    0
    ${length}   get length    ${list_so_luong_san_pham}
    FOR    ${index}    IN RANGE    ${length}
        ${tong_so_luong}    evaluate    ${tong_so_luong}+${list_so_luong_san_pham[${index}]}
        ${tong_tien_hang}   evaluate    ${tong_tien_hang}+${list_gia_ban_san_pham[${index}]}*${list_so_luong_san_pham[${index}]}
    END
    ${tong_cong}        evaluate    ${tong_tien_hang}-${giam_gia}
    Kiểm tra giá trị mã đặt hàng                    ${ma_dh_kv}
    Kiểm tra giá trị tên khách hàng                 ${ma_kh}
    Kiểm tra trạng thái đơn hàng                    ${trang_thai}
    Kiểm tra giá trị người nhận                     ${ten_kh}
    Kiểm tra giá trị điện thoại                     ${dien_thoai}
    Kiểm tra giá trị địa chỉ                        ${dia_chi}
    Kiểm tra giá trị khu vực                        ${dia_chi}
    Kiểm tra giá trị phường xã                      ${phuong_xa}
    Kiểm tra danh sách hàng hóa trong đơn hàng
    ...     ${list_ma_hang_tren_kv}
    ...     ${list_ten_san_pham_tren_KV}
    ...     ${list_so_luong_san_pham}
    ...     ${list_don_gia_san_pham}
    ...     ${list_giam_gia_san_pham}
    ...     ${list_gia_ban_san_pham}
    ...     ${list_thanh_tien}
    Kiểm tra tổng số lượng của đơn hàng             ${tong_so_luong}
    Kiểm tra tổng tiền hàng của đơn hàng            ${tong_tien_hang}
    Kiểm tra giảm giá của đơn hàng                  ${giam_gia}
    Kiểm tra tổng giá của đơn hàng                  ${tong_cong}
    Kiểm tra số tiền khách đã trả của đơn hàng      0

Tính số lượng đặt hàng
    [Arguments]    ${so_luong_old}
    ${status}    ${KH_dat}    run keyword and ignore error    Lấy số lượng hàng khách hàng đã đặt
    ${so_luong_old}    convert to integer    ${so_luong_old}
    ${KH_dat}    set variable if   '${status}'=='FAIL'   0    ${KH_dat}
    ${KH_dat}     convert to integer    ${KH_dat}
    ${so_luong}    evaluate    ${so_luong_old}+${KH_dat}
    set test variable    ${so_luong}    ${so_luong}

Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng
    [Arguments]    ${invoice_code}
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    FOR    ${i}    IN RANGE    ${retry}
        sleep    ${retry_interval}
        ${check}    run keyword and return status    tìm kiếm đơn đặt hàng lỗi theo mã đặt hàng   ${invoice_code}
        exit for loop if    ${check}
    END
    run keyword if    '${check}'=='False'    Fail    Không tìm thấy đơn đặt hàng lỗi trên popup sync đơn hàng

Thay đổi giá trị tồn kho
    [Arguments]    ${so_luong}
    Nhập giá trị tồn kho    ${so_luong}
    Lưu thay đổi hàng hóa

Kiểm tra liên kết hàng hoá giữa sàn và KV
    [Arguments]     ${list_san_pham_san}    ${list_san_pham_kv}
    ${length}     Get Length    ${list_san_pham_san}
    FOR    ${index}      IN RANGE    ${length}
        ${text}    Tìm kiếm hàng hoá trên sàn TMDT     Shopee     ${shopee_shop}    ${list_san_pham_san[${index}]}
        ${check}    run keyword and return status    should contain     ${text}    ${list_san_pham_kv[${index}]}
        run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet     ${list_san_pham_san[${index}]}     ${list_san_pham_kv[${index}]}
        Đóng menu danh sách hàng liên kết
    END

Tạo đơn đặt hàng trên sàn shopee
    [Arguments]    ${input_shop_shopee}     ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     ${giam_gia}=0   ${don_hang}=don_hang
    ${info}    create order Shopee     ${input_shop_shopee}  ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${giam_gia}
    ${get_ma_dh_shopee}     get from dictionary    ${info}     ma_dh_shopee
    ${item_id}              get from dictionary    ${info}     item_id
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${ma_dh_kv}   Catenate    DHSPE_${get_ma_dh_shopee}
    ${ma_kh}      Catenate    KHSPE${get_ma_dh_shopee} - ${ten_kh}
    ${ma_hd}      catenate    HDSPE_${get_ma_dh_shopee}
    set test variable   ${ma_dh}            ${get_ma_dh_shopee}
    set test variable   ${${don_hang}}      ${ma_dh_kv}
    set test variable   ${ma_hd_kv}         ${ma_hd}
    set test variable   ${get_item_id}      ${item_id}
    set test variable   ${ma_kh}            ${ma_kh}
    set test variable   ${ten_kh}           ${ten_kh}
    set test variable   ${dien_thoai}       ${dien_thoai}
    set test variable   ${dia_chi}          ${dia_chi}
    set test variable   ${phuong_xa}        ${phuong_xa}
    log to console     Check mã đơn hàng ${ma_dh_kv}
    Call shopee webhook create order    ${get_ma_dh_shopee}    READY_TO_SHIP

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${retry}    evaluate    ${retry}+1
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Chuyển trạng thái đơn hàng
    [Arguments]    ${input_shop_shopee}    ${get_ma_dh_shopee}    ${input_order_status}   ${logistics_status}
    Update order status Shopee thr API    ${input_shop_shopee}   ${get_ma_dh_shopee}    ${input_order_status}   ${logistics_status}

Xoá liên kết hàng hoá
    [Arguments]     ${ten_san_pham_tren_san}
    Đi đến 'Thiết lập cửa hàng'
    xoá hàng hoá liên kết trên sàn và KV    Shopee    ${shopee_shop}    ${ten_san_pham_tren_san}

Teardown cho Tạo đơn hàng và Hoá đơn
    [Arguments]    ${ma_hd_kv}    ${ma_dh_kv}
    Delete invoice by invoice code    ${ma_hd_kv}
    Delete order frm Order code    ${ma_dh_kv}
    Bật lại chức năng tự động chọn click đã chuyển hoàn
    close all browsers