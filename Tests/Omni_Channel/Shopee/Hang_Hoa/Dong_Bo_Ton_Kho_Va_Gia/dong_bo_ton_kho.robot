*** Settings ***
Resource           dong_bo_ton_kho_va_gia_kw.robot
Suite Setup        Login qua API
Test Setup         Run keywords
                   ...  Check test run condition
                   ...  AND
                   ...  Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
Suite Teardown     Close all browsers
Test Teardown      Run keywords
                   ...  Log skip test condition
                   ...  AND
                   ...  close all browsers

*** Test Cases ***
[Shopee] Đồng bộ tồn kho trên shopee
    [Tags]    omni    KOL-1623  shopee   smoke   system    live   dev  inventory
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ số lượng bán
    Tùy chỉnh cấu hình đồng bộ số lượng bán                                 Tồn kho - Đặt hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Mapping hàng hóa trên sàn                                               AUTOinventoryCaseShopee      AUTOinventoryCase1
    Lấy item id của sản phẩm trên shopee                                    AUTOinventoryCaseShopee      id_hang_hoa
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOinventoryCase1
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho
    Tính giá trị tồn kho không bao gồm hàng đẵ đặt                          AUTOinventoryCase1
    Kiểm tra đồng bộ tồn kho trên Shopee thông qua API

[Shopee] Đồng bộ tồn trên shopee với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    omni        KOL-7693     shopee   system   live   dev    inventory
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      Bảng giá chung
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${shopee_shop}
    Liên kết hàng hóa đầu tiên trên shopee với hàng hóa trên kiotviet       AUTOPriceSync1      AUTOPriceSync
    Chọn danh sách hàng liên kết theo tên shop                              ${shopee_shop}
    Liên kết hàng hóa thứ 2 trên shopee với hàng hóa trên kiotviet          AUTOPriceSync2      AUTOPriceSync
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOPriceSync
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho
    Tính giá trị tồn kho không bao gồm hàng đẵ đặt                          AUTOPriceSync
    Kiểm tra đồng bộ tồn kho 1n trên Shopee thông qua API

[Shopee] Đồng bộ tồn và giá sau khi xóa và thêm mới kết nối gian hàng
    [Tags]    omni  shopee   system    inventory    KOL-8628
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Xóa liên kết sàn                                                        Platform SANDBOX 3218 156a2bd931afe97f20ba
    Thêm kết nối gian hàng tmdt
    Mở menu cập nhật kết nối sàn giao dịch                                  Platform SANDBOX 3218 156a2bd931afe97f20ba
    Bật tính năng đồng bộ giá bán
    Bật tính năng đồng bộ số lượng bán
    Tùy chỉnh cấu hình đồng bộ số lượng bán                                 Tồn kho
    Tùy chỉnh cấu hình đồng bộ giá bán                                      Bảng giá chung
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              Platform SANDBOX 3218 156a2bd931afe97f20ba
    Liên kết hàng hóa đầu tiên trên shopee với hàng hóa trên kiotviet       áo ba lỗ họa tiết 214260     AUTOinventoryCase1
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOinventoryCase1
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho
    Chọn cập nhật hàng hóa
    Thay đổi giá bán tăng
    Tính giá trị tồn kho không bao gồm hàng đẵ đặt                          AUTOinventoryCase1
    Kiểm tra đồng bộ giá trên Shopee thông qua API
    Kiểm tra đồng bộ tồn kho trên Shopee thông qua API
