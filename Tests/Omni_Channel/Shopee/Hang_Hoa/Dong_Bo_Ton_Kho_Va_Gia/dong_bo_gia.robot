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
[Shopee] Đồng bộ giá bán trên shopee theo bảng giá chung
    [Tags]    omni    KOL-1624  shopee   smoke   system   live    dev   price
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      Bảng giá chung
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${shopee_shop}
    Liên kết hàng hóa đầu tiên trên shopee với hàng hóa trên kiotviet       shopee2000356as      AUTOTLGBcase1
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOTLGBcase1
    Chọn cập nhật hàng hóa
    Thay đổi giá bán tăng
    Đi đến 'Danh mục'
    Kiểm tra đồng bộ giá trên Shopee thông qua API

[Shopee] Thay đổi bảng giá đồng bộ trên shopee
    [Tags]    omni    KOL-7702    shopee   system   live   dev    price
    Kiểm tra hàng hóa KV đã được tạo                                        AutoSyncPricebookShopeeSKU     AutoSyncPricebookShopee
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      AutoPricebook
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${shopee_shop}
    Liên kết hàng hóa đầu tiên trên shopee với hàng hóa trên kiotviet       AutoSyncPricebookShopee        AutoSyncPricebookShopee
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Thêm mới hàng hóa vào bảng giá                                          AutoSyncPricebookShopee
    Mở thiết lập sửa bảng giá
    Thay đổi giá bán thay đổi theo VND
    Lấy giá bán mới                                                         AutoSyncPricebookShopee
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API

[Shopee] Thêm hàng hóa vào bảng giá thiết lập
    [Tags]    omni    KOL-7703     shopee   system   live   dev     price
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Xóa hàng hóa trong bảng giá                                             AutoSyncPricebookShopee
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      AutoPricebook
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${shopee_shop}
    Liên kết hàng hóa đầu tiên trên shopee với hàng hóa trên kiotviet       AutoSyncPricebookShopee     AutoSyncPricebookShopee
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Mở thiết lập sửa bảng giá
    Thay đổi giá bán thay đổi theo VND
    Thêm mới hàng hóa vào bảng giá                                          AutoSyncPricebookShopee
    Lấy giá bán mới                                                         AutoSyncPricebookShopee
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API

[Shopee] Xóa hàng hóa khỏi bảng giá thiết lập
    [Tags]    omni     KOL-7704     shopee   system   live   dev    price
    Kiểm tra hàng hóa KV đã được tạo                                        AutoSyncPricebookShopeeSKU     AutoSyncPricebookShopee
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      AutoPricebook
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Mapping hàng hóa trên sàn                                               shopee10001l1      AutoSyncPricebookShopeeSKU
    Lấy item id của sản phẩm trên shopee                                    shopee10001l1      id_hang_hoa
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Xóa hàng hóa trong bảng giá                                             AutoSyncPricebookShopee
    Lấy giá của hàng hóa đồng bộ theo bảng giá chung                        AutoSyncPricebookShopeeSKU
    Mở thiết lập sửa bảng giá
    Thay đổi giá bán thay đổi theo VND
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn

[Shopee] Đồng bộ giá bán trên shopee với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    omni    KOL-7705    shopee   system   live   dev  price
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
    Thay đổi giá bán tăng
    Kiểm tra đồng bộ giá trên Shopee thông qua API

[Shopee] Mở đồng bộ giá bán sau đó thêm hàng hóa vào bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    omni    KOL-7706    shopee   system   live   dev    price
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Xóa hàng hóa trong bảng giá                                             AUTOPriceSync
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      AutoPricebook
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Mapping hàng hóa trên sàn                                               AUTOPriceSync1      AUTOPriceSync
    Lấy item id của sản phẩm trên shopee                                    AUTOPriceSync1      id_hang_hoa
    Mapping hàng hóa trên sàn                                               AUTOPriceSync2      AUTOPriceSync
    Lấy item id của sản phẩm trên shopee                                    AUTOPriceSync2      id_hang_hoa_2
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Mở thiết lập sửa bảng giá
    Thay đổi giá bán thay đổi theo VND
    Thêm mới hàng hóa vào bảng giá                                          AUTOPriceSync
    Lấy giá bán mới                                                         AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API

[Shopee] Xóa hàng hóa khỏi bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    omni    KOL-7707    shopee   system   live   dev    price
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Thêm mới hàng hóa vào bảng giá                                          AUTOPriceSync
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      AutoPricebook
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Mapping hàng hóa trên sàn                                               AUTOPriceSync1      AUTOPriceSync
    Lấy item id của sản phẩm trên shopee                                    AUTOPriceSync1      id_hang_hoa
    Mapping hàng hóa trên sàn                                               AUTOPriceSync2      AUTOPriceSync
    Kiểm tra hàng hóa đã đồng bộ                                            AutoPricebook       AUTOPriceSync       AUTOPriceSync1
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Xóa hàng hóa trong bảng giá                                             AUTOPriceSync
    Lấy giá của hàng hóa đồng bộ theo bảng giá chung                        AUTOPriceSync
    Mở thiết lập sửa bảng giá
    Thay đổi giá bán thay đổi theo VND
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn

[Shopee] Thêm hàng hóa vào bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn rồi mở đồng bộ giá bán
    [Tags]    omni    KOL-7708    shopee   system   live   dev      price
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
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Mở thiết lập sửa bảng giá
    Thay đổi giá bán thay đổi theo VND
    Thêm mới hàng hóa vào bảng giá                                          AUTOPriceSync
    Lấy giá bán mới                                                         AUTOPriceSync
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      AutoPricebook
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API