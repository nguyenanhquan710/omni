*** Settings ***
Resource           dong_bo_ton_kho_va_gia_kw.robot
Test Setup         Run keywords
                   ...  Check test run condition
                   ...  AND
                   ...  Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
Suite Teardown     Close all browsers
Test Teardown      Run keywords
                   ...  Log skip test condition
                   ...  AND
                   ...  Close browser

*** Test Cases ***
[Shopee] Đồng bộ tồn kho trên shopee
    [Tags]    KOL-1623  shopee   smoke   system    live   dev   quick  important
    fail
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ số lượng bán
    Tùy chỉnh cấu hình đồng bộ số lượng bán                                 Tồn kho - Đặt hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${shopee_shop}
    Liên kết hàng hóa đầu tiên trên shopee với hàng hóa trên kiotviet       AUTOinventoryCaseShopee     AUTOinventoryCase1
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOinventoryCase1
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho
    Tính giá trị tồn kho không bao gồm hàng đẵ đặt                          AUTOinventoryCase1
    Kiểm tra đồng bộ tồn kho trên Shopee thông qua API

[Shopee] Đồng bộ giá bán trên shopee
    [Tags]   KOL-1624  shopee   smoke   system   live    dev    quick
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      Bảng giá chung
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${shopee_shop}
    Liên kết hàng hóa đầu tiên trên shopee với hàng hóa trên kiotviet       AUTOTLGBcaseShopee      AUTOTLGBcase1
    Chọn danh sách hàng liên kết theo tên shop                              ${shopee_shop}
    Liên kết hàng hóa thứ 2 trên shopee với hàng hóa trên kiotviet          AUTOinventoryCaseShopee     AUTOinventoryCase1
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOTLGBcase1
    Chọn cập nhật hàng hóa
    Thay đổi giá bán tăng
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOinventoryCase1
    Chọn cập nhật hàng hóa
    Thay đổi giá bán giảm
    Kiểm tra đồng bộ giá trên Shopee thông qua API

[Shopee] Thay đổi bảng giá đồng bộ trên shopee
    [Tags]    shopee   system   live   dev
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
    Thêm mới hàng hóa vào bảng giá                                          AutoSyncPricebookShopee
    Mở thiết lập sửa bảng giá
    Thay đổi giá bán thay đổi theo VND
    Lấy giá bán mới                                                         AutoSyncPricebookShopee
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API

[Shopee] Thêm hàng hóa vào bảng giá thiết lập
    [Tags]    shopee   system   live   dev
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
    [Tags]    shopee   system   live   dev
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      AutoPricebook
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${shopee_shop}
    Liên kết hàng hóa đầu tiên trên shopee với hàng hóa trên kiotviet       AutoSyncPricebookShopee     AutoSyncPricebookShopee
    Lấy giá của hàng hóa trên sàn tmdt
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Xóa hàng hóa trong bảng giá                                             AutoSyncPricebookShopee
    Mở thiết lập sửa bảng giá
    Thay đổi giá bán thay đổi theo VND
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn