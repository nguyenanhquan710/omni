*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API

*** Variables ***
${SUITE_DOCUMENTATION}      ...    Key: 1, Value: "Chờ xử lý"                           Key: 6, Value: "Đã hủy"
                            ...    Key: 7, Value: "Đang lấy hàng",                      Key: 3, Value: "Giao thành công"
                            ...    Key: 8, Value: "Chờ lấy lại"                         Key: 11, Value: "Chờ chuyển hoàn"
                            ...    Key: 9, Value: "Đã lấy hàng"                         Key: 4, Value: "Đang chuyển hoàn"
                            ...    Key: 2, Value: "Đang giao hàng"                      Key: 12, Value: "Chờ chuyển hoàn lại"
                            ...    Key: 10, Value: "Chờ giao lại"                       Key: 5, Value: "Đã chuyển hoàn"
*** Test Cases ***
[Shopee] Kiểm tra case trả final_shipping_fee về sau, buyer_paid_shipping_fee về trước
    [Documentation]     Khi "final_shipping_fee":0, không hiển thị trường Phí vận chuyển
    [Tags]     KOL-12864     api    shopee    system    dev   price    order
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP00909146887hsyk                    3747Shopee33trogia    KOL-3747 Đồng bộ trợ giá shopee sinh
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           87000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                      ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng có phí sàn thu shopee                                ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}    0
                                                                    ...    service_fee=1000    seller_transaction_fee=3000     commission_fee=2000    final_shipping_fee=-0    buyer_paid_shipping_fee=5000
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}    "CompareDPrice":6000    "CommissionFee\\",\\"Value\\":2000
                                                                    ...      "ServiceFee\\",\\"Value\\":1000      "SellerTransactionFee\\",\\"Value\\":3000

[Shopee] Kiểm tra phí trả DTGH khi (final_shipping_fee + buyer_paid_shipping_fee) = 0 và chưa thanh toán với DTGH
    [Tags]    KOL-12844    api    shopee    system    dev   price    order
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP00909146887hsyk                    3747Shopee33trogia    KOL-3747 Đồng bộ trợ giá shopee sinh
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           87000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                      ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng có phí sàn thu shopee                                ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}    0
                                                                    ...    service_fee=1000    seller_transaction_fee=3000     commission_fee=2000    final_shipping_fee=-2000    buyer_paid_shipping_fee=2000
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}    "CompareDPrice":6000    "CommissionFee\\",\\"Value\\":2000
                                                                    ...      "ServiceFee\\",\\"Value\\":1000      "SellerTransactionFee\\",\\"Value\\":3000

    Update trạng thái hóa đơn                                       ${ma_dh}            READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}            "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}            1
    Kiểm tra thông tin hóa đơn                                      ${ma_dh}    "CompareDPrice":6000    "CommissionFee\\",\\"Value\\":2000
                                                                    ...      "ServiceFee\\",\\"Value\\":1000

    Update order status thr API                                     ${shopee_shop}      ${ma_dh}           COMPLETED
    Cập nhật trạng thái logistic                                    ${ma_dh}     LOGISTICS_DELIVERY_DONE
    Call shopee webhook create order                                ${ma_dh}           COMPLETED
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        3    #đã giao thành công
    Kiểm tra phí trả đối tác giao hàng                              ${ma_dh}        6000.0

[Shopee] Kiểm tra case (buyer_paid_shipping_fee + final_shipping_fee) > 0 và có Trợ giá Shopee
    [Documentation]    3. Kiểm tra Phí trả ĐTGH ở đơn hàng và hóa đơn    4. Kiểm tra Phí trả  ĐTGH ở form "Thanh toán với DTGH"
    ...    5. Kiểm tra Phí trả sàn ở Quản lý đơn sàn    6. Kiểm tra mục Đối tác giao hàng     7. Kiểm tra mục Quản lý thu khác     8. Kiểm tra hiển thị thu khác vừa tạo ở mhbh
    [Tags]     KOL-12847     api    shopee    system    dev   price    order
    Kiểm tra thu khác đã được tạo                                   THSPE_663079     Trợ giá shopee
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP00909146887hsyk                    3747Shopee33trogia    KOL-3747 Đồng bộ trợ giá shopee sinh
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           87000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                      ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng có phí sàn thu shopee                                ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}    4000
                                                                    ...    service_fee=1000    seller_transaction_fee=3000     commission_fee=2000    final_shipping_fee=-2000    buyer_paid_shipping_fee=5000
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}    "CompareDPrice":6000    "CommissionFee\\",\\"Value\\":2000      "SurchargeId":${id_thu_khac},"SurValue":4000.0000,"Price":4000.0000
                                                                    ...      "ServiceFee\\",\\"Value\\":1000      "SellerTransactionFee\\",\\"Value\\":3000     "SurValue":4000.0000,"Price":4000.0000

    Update trạng thái hóa đơn                                       ${ma_dh}            READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}            "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}            1
    Kiểm tra thông tin thu lệch phí vận chuyển                      THSPE_663079       "Name":"Trợ giá Shopee"     "Value":20000     "isActive":true
    Kiểm tra thông tin hóa đơn                                      ${ma_dh}    "CompareDPrice":6000    "CommissionFee\\",\\"Value\\":2000      "SurchargeId":${id_thu_lech_ph_vc},"SurValue":4000.0000,"Price":4000.0000
                                                                    ...      "ServiceFee\\",\\"Value\\":1000      "SellerTransactionFee\\",\\"Value\\":3000     "SurValue":4000.0000,"Price":4000.0000
                                                                    ...      "UsingCod":1,"Surcharge":4000.0000
    Update order status thr API                                     ${shopee_shop}      ${ma_dh}           COMPLETED
    Cập nhật trạng thái logistic                                    ${ma_dh}     LOGISTICS_DELIVERY_DONE
    Call shopee webhook create order                                ${ma_dh}           COMPLETED
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        3    #đã giao thành công
    Kiểm tra phí trả đối tác giao hàng                              ${ma_dh}        6000.0
    Kiểm tra hóa đơn tại đối tác giao hàng                          ${ma_dh}       "SubTotal":91000.0000      "SurValue":4000.0000,"Price":4000     "CompareDPrice":6000

[Shoppee] Kiểm tra case (buyer_paid_shipping_fee + final_shipping_fee) > 0 và không có Trợ giá Shopee
    [Tags]     KOL-12846     api    shopee    system    dev   price    order
    Kiểm tra thu khác đã được tạo                                   THSPE_663079     Trợ giá shopee
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP00909146887hsyk                    3747Shopee33trogia    KOL-3747 Đồng bộ trợ giá shopee sinh
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           87000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                      ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng có phí sàn thu shopee                                ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}    0
                                                                    ...    service_fee=1000    seller_transaction_fee=3000     commission_fee=2000    final_shipping_fee=-2000    buyer_paid_shipping_fee=5000
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}    "CompareDPrice":6000    "CommissionFee\\",\\"Value\\":2000
                                                                    ...      "ServiceFee\\",\\"Value\\":1000      "SellerTransactionFee\\",\\"Value\\":3000

    Update trạng thái hóa đơn                                       ${ma_dh}            READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}            "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}            1
    Kiểm tra thông tin thu lệch phí vận chuyển                      THSPE_60589       "Name":"Trợ giá Shopee"     "Value":5000     "isActive":false
    Kiểm tra thông tin hóa đơn                                      ${ma_dh}    "CompareDPrice":6000    "CommissionFee\\",\\"Value\\":2000
                                                                    ...      "ServiceFee\\",\\"Value\\":1000      "SellerTransactionFee\\",\\"Value\\":3000
                                                                    ...      "UsingCod":1,"Surcharge":0.0000

[Shopee] Kiểm tra phí trả DTGH khi (final_shipping_fee + buyer_paid_shipping_fee) = 0 và đã thanh toán với DTGH
    [Tags]    KOL-12845    api    shopee    system    dev   price    order
    Kiểm tra thu khác đã được tạo                                   THSPE_60589      Trợ giá Shopee
    Cập nhật thông tin trợ giá shopee                               THSPE_60589     4000
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP00909146887hsyk                    3747Shopee33trogia    KOL-3747 Đồng bộ trợ giá shopee sinh
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           87000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                      ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng có phí sàn thu shopee                                ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}    0
                                                                    ...    service_fee=1000    seller_transaction_fee=3000     commission_fee=2000    final_shipping_fee=-2000   buyer_paid_shipping_fee=2000
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Update trạng thái hóa đơn                                       ${ma_dh}            READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}            "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}            1
    Click Thanh toán với đối tác giao hàng cho hóa đơn shopee       ${ma_dh}
    Kiểm tra phí trả đối tác giao hàng                              ${ma_dh}            6000
    Kiểm tra hóa đơn tại đối tác giao hàng                          ${ma_dh}            "SubTotal":87000

[Shopee] Đồng bộ trợ giá shopee hoàn lại khi trả hàng
    [Tags]    KOL-3747      api    shopee    system    dev   price    order
    Kiểm tra thu khác đã được tạo                                   THSPE_60589      Trợ giá Shopee
    Cập nhật thông tin trợ giá shopee                               THSPE_60589     5000
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP00909146887hsyk                    3747Shopee33trogia    KOL-3747 Đồng bộ trợ giá shopee sinh
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           87000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                      ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}    tro_gia_shopee=8000
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}            "SurValue":8000     "Price":8000
    Update trạng thái hóa đơn                                       ${ma_dh}            READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}            "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}            1
    Kiểm tra thông tin hóa đơn                                      ${ma_hd}            SurValue":8000.0000,"Price":8000.0000

[Shopee] Tạo đơn hàng không có phí vận chuyển buyer_paid_shipping_fee
    [Documentation]    Given kiểm tra trường phí trả DTGH của đơn hàng shopee
            ...    1: When tạo đơn hàng  có "final_shipping_fee":2000,"commission_fee":2000,"service_fee":2000,"seller_transaction_fee":2000,
            ...    "buyer_paid_shipping_fee": 0,"seller_coin_cash_back":2000 => Chuyển trạng thái       READY_TO_SHIP
            ...    Then trường phí trả DTGH tại đặt hàng và hóa đơn view như sau : phí vận chuyển = -2000, phí cố định = 2000,
            ...     phí dịch vụ = 2000,phí thanh toán = 2000 , tổng phí : 4000
            ...     Phí vận chuyển (Không tính trợ giá) = - (phí vận chuyển thực tế (final_shipping_fee) + phí vận chuyển ng mua trả (buyer_paid_shipping_fee ))
    [Tags]    KOL-3748         api    shopee        system     dev   price    order
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP00909146887hsyk                    3747Shopee33trogia    KOL-3747 Đồng bộ trợ giá shopee sinh
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           87000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                      ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng có phí sàn thu shopee                                ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
                                                                    ...    service_fee=2000    seller_transaction_fee=2000     commission_fee=2000    final_shipping_fee=2000    buyer_paid_shipping_fee=0
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}    "CompareDPrice":6000         "CommissionFee\\",\\"Value\\":2000
                                                                    ...      "ServiceFee\\",\\"Value\\":2000      "SellerTransactionFee\\",\\"Value\\":2000
                                      ##    #########Kiểm tra Lịch sử đồng bộ
    Update trạng thái hóa đơn                                       ${ma_dh}            READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}            "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}            1
    Kiểm tra thông tin hóa đơn                                      ${ma_hd}    "CompareDPrice":6000         "CommissionFee\\",\\"Value\\":2000
                                                                    ...      "ServiceFee\\",\\"Value\\":2000      "SellerTransactionFee\\",\\"Value\\":2000
                                                                    ...      "TotalPrice":6000

[Shopee] Tạo đơn hàng có phí vận chuyển buyer_paid_shipping_fee
    [Documentation]    When tạo đơn hàng  có "final_shipping_fee":2000,"commission_fee":2000,"service_fee":2000,
    ...    "seller_transaction_fee":2000,"buyer_paid_shipping_fee": 0,"seller_coin_cash_back":2000
    ...    => Chuyển trạng thái       READY_TO_SHIP => SHIPPED => Update phí vận chuyển thực tế buyer_paid_shipping_fee"= 2000
    ...    Then trường phí trả DTGH tại đặt hàng và hóa đơn view như sau : phí vận chuyển = 0 , phí cố định = 2000,
    ...    phí dịch vụ = 2000,phí thanh toán = 2000 , tổng phí : 6000
    [Tags]    KOL-3749    api    shopee        system     dev   price    order
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP00909146887hsyk                    3747Shopee33trogia    KOL-3747 Đồng bộ trợ giá shopee sinh
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           87000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                      ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng có phí sàn thu shopee                                ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
                                                                    ...    service_fee=8000    seller_transaction_fee=7000     commission_fee=7000    final_shipping_fee=6000    buyer_paid_shipping_fee=20000
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}    "CompareDPrice":22000.0000       "CommissionFee\\",\\"Value\\":7000
                                                                    ...      "ServiceFee\\",\\"Value\\":8000      "SellerTransactionFee\\",\\"Value\\":7000
                                      ##    #########Kiểm tra Lịch sử đồng bộ
    Update trạng thái hóa đơn                                       ${ma_dh}            READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}            "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}            1
    Kiểm tra thông tin hóa đơn                                      ${ma_hd}    "CompareDPrice":22000        "CommissionFee\\",\\"Value\\":7000
                                                                    ...      "ServiceFee\\",\\"Value\\":8000      "SellerTransactionFee\\",\\"Value\\":7000
                                                                    ...      "TotalPrice":22000

[Shopee] Kiểm tra trường phí trả ĐTGH khi đồng bộ hoá đơn qua danh sách lỗi
    [Documentation]    When tạo đơn hàng  có "final_shipping_fee":2000,"commission_fee":2000,"service_fee":2000,"seller_transaction_fee":2000,
    ...     "buyer_paid_shipping_fee": 0,"seller_coin_cash_back":2000
    ...     với hàng hóa lô date trên sàn => Chuyển trạng thái       READY_TO_SHIP => Đơn hàng vào DS hóa đơn lỗi =>
    ...     Chuyển trạng thái SHIPPED => update phí vận chuyển thực tế buyer_paid_shipping_fee"= 2000 => Đồng bộ lại hóa đơn lỗi

    ...     Then trường phí trả DTGH tại đặt hàng và hóa đơn view như sau : phí vận chuyển = 0 , phí cố định = 2000,
    ...     phí dịch vụ = 2000,phí thanh toán = 2000 , tổng phí : 6000
    [Tags]    KOL-3750    api    shopee        system     dev   price    order
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP9555559057                    KOL1680SHOPEEiMEI    KOL-1680 Tạo đơn đặt hàng IMEI shopee 47sfe
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           90000
    Kiểm tra hàng hóa imei KV đã được tạo                           ${ma_hh_KV}                 ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                              ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng có phí sàn thu shopee                                ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
                                                                    ...    service_fee=2000    seller_transaction_fee=2000     commission_fee=2000    final_shipping_fee=2000    buyer_paid_shipping_fee=880
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}    "CompareDPrice":6000         "CommissionFee\\",\\"Value\\":2000
                                                                    ...      "ServiceFee\\",\\"Value\\":2000      "SellerTransactionFee\\",\\"Value\\":2000
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}
#    #########Kiểm tra Lịch sử đồng bộ
    Update trạng thái hóa đơn                                       ${ma_dh}                    READY_TO_SHIP
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_dh}
    ...                                                             ${ma_hh_KV}: chưa được chọn Serial/IMEI để tạo hóa đơn;
    Đồng bộ lại hóa đơn imei lỗi                                    ${ma_hd}
    Chờ đến khi hóa đơn tạo thành công                              ${ma_hd}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}                    "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}                    1
    Kiểm tra thông tin hóa đơn                                      ${ma_hd}    "CompareDPrice":6000        "CommissionFee\\",\\"Value\\":2000
                                                                    ...      "ServiceFee\\",\\"Value\\":2000      "SellerTransactionFee\\",\\"Value\\":2000
                                                                    ...      "TotalPrice":6000
*** Keywords ***
Kiểm tra hóa đơn tại đối tác giao hàng
    [Arguments]     ${ma_hd}    @{check_msg}
    ${resp}    Lấy thông tin hóa đơn tại đối tác giao hàng shopee     ${ma_hd}
    should contains     ${resp.text}    @{check_msg}

Kiểm tra phí trả đối tác giao hàng
    [Arguments]     ${ma_hd}    ${phi_tra_dtgh}
    ${resp}    Lấy thông tin Phí cần trả đối tác giao hàng     ${ma_hd}
    ${check_inf}    get value from json     ${resp.json()}     $..Data[?(@.DocumentCode=='HDSPE_${ma_hd}')]
    log    ${check_inf}
    ${balance_list}    get value from json     ${resp.json()}     $..Data..Balance
    ${value}    evaluate    ${balance_list[0]}-${balance_list[1]}
    run keyword if     ${value}<0    should be equal as numbers    ${value}    -${phi_tra_dtgh}
    run keyword if     ${value}>0    should be equal as numbers    -${value}    -${phi_tra_dtgh}

Kiểm tra thông tin thu lệch phí vận chuyển
    [Arguments]     ${search_key}      @{check_inf}    # tên hoặc mã thu lệch phí vận chuyển
    ${resp}    Lấy thông tin tên loại thu khác shopee      ${search_key}
    should contains       ${resp.text}     @{check_inf}
    set test variable     ${id_thu_lech_ph_vc}     ${resp.json()['Data'][0]['Id']}

Kiểm tra hàng hóa imei KV đã được tạo
    [Arguments]     ${ma_hh}    ${ten_hh}   ${nhom_hh}=auto_test    ${gia_ban}=80000
    ${get_pr_id}    Get product ID    ${ma_hh}
    run keyword if    '${get_pr_id}'=='0'    Add imei product thr API    ${ma_hh}    ${ten_hh}    ${nhom_hh}    ${gia_ban}
    ${ton_kho}    Lấy thông tin tồn kho hh KV qua API      ${ma_hh}
    ${ton_kho}    convert to number      ${ton_kho}
    run keyword if     ${ton_kho}<50     Tạo Imei ngẫu nhiên cho Hàng hoá Imei qua API       ${ma_hh}      70

Tạo đơn đặt hàng có phí sàn thu shopee
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}    ${list_so_luong_san_pham}    ${list_gia_san_pham}     ${tro_gia_shopee}=0    ${service_fee}=0    ${seller_transaction_fee}=0
    ...     ${commission_fee}=0     ${final_shipping_fee}=0    ${buyer_paid_shipping_fee}=0    ${giam_gia_dh}=0
    ${info}    Tạo đơn đặt hàng shopee có các phí sàn thu     ${input_shopee}    ${list_sku_san_pham}    ${list_so_luong_san_pham}    ${list_gia_san_pham}     ${tro_gia_shopee}    ${service_fee}    ${seller_transaction_fee}
    ...     ${commission_fee}    ${final_shipping_fee}    ${buyer_paid_shipping_fee}    ${giam_gia_dh}
    ${get_ma_dh_shopee}     get from dictionary    ${info}     ma_dh_shopee
    ${item_id}              get from dictionary    ${info}     item_id
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${ma_dh_kv}   Catenate    DHSPE_${get_ma_dh_shopee}
    ${ma_kh}      Catenate    KHSPE${get_ma_dh_shopee} - ${ten_kh}
    ${ma_hd}      catenate    HDSPE_${get_ma_dh_shopee}
    set test variable   ${ma_dh}        ${get_ma_dh_shopee}
    set test variable   ${ma_dh_kv}     ${ma_dh_kv}
    set test variable   ${ma_hd}        ${ma_hd}
    set test variable   ${get_item_id}  ${item_id}
    set test variable   ${ma_kh}        ${ma_kh}
    set test variable   ${ten_kh}       ${ten_kh}
    set test variable   ${dien_thoai}   ${dien_thoai}
    set test variable   ${dia_chi}      ${dia_chi}
    set test variable   ${phuong_xa}    ${phuong_xa}
    log to console     Check mã đơn hàng ${ma_dh}
    Tạo thông tin giao hàng                                         ${shopee_shop}     ${ma_dh}
    Call shopee webhook create order                                ${ma_dh}           READY_TO_SHIP

Kiểm tra thu khác đã được tạo
    [Arguments]      ${ma_thu_khac}    ${ten_loai_thu_khac}
    ${resp1}    Lấy thông tin tên loại thu khác shopee    ${ma_thu_khac}
    ${check}    run keyword and return status     Log     ${resp1.json()['Data'][0]['Id']}
    run keyword if     '${check}'=='False'     Thêm loại thu khác     ${ma_thu_khac}     ${ten_loai_thu_khac}
    set test variable      ${id_thu_khac}    ${resp1.json()['Data'][0]['Id']}

Tính số lượng tồn mới
    [Arguments]     ${ma_sp_kv}
    ${ton_kho}    Lấy thông tin tồn kho hh KV qua API    ${ma_sp_kv}
    ${dat_hang}    Lấy thông tin khách hàng đặt qua API    ${ma_sp_kv}
    ${ton_moi}     evaluate     ${ton_kho}+${dat_hang}+2
    ${ton_moi}    set test variable     ${ton_moi}

Kiểm tra hóa đơn trong danh sách lỗi
    [Arguments]    ${ma_hd_kv}    @{check_msg}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách hóa đơn lỗi   ${ma_hd_kv}    @{check_msg}

Kiểm tra danh sách hóa đơn lỗi
    [Arguments]    ${ma_hd_kv}    @{check_msg}
    ${response}     Lấy danh sách hóa đơn lỗi   ${ma_hd_kv}
    should contain    ${response.text}      ${ma_hd_kv}    @{check_msg}

Kiểm tra đơn hàng trong danh sách lỗi
    [Arguments]    ${ma_dh_kv}     @{check_msg}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách đơn lỗi   ${ma_dh_kv}      ${response.text}      @{check_msg}

Kiểm tra danh sách đơn lỗi
    [Arguments]    ${ma_dh_kv}     @{check_msg}
    ${response}     Lấy danh sách đơn hàng lỗi
    should contain      ${response.text}      ${ma_dh_kv}      @{check_msg}

Hủy đơn đặt hàng trên sàn shopee
    [Arguments]      ${ma_dh}
    Update order status cancelled Shopee thr API                    ${shopee_shop}      ${ma_dh}    CANCELLED
    Call shopee webhook create order                                ${ma_dh}            CANCELLED
    Kiểm tra đơn hàng shopee ở tab đã hủy                           ${ma_dh}

Kiểm tra thông tin hóa đơn
    [Documentation]     Keyword đi kèm tạo đơn đặt hàng, phải tạo các biến kiểm tra cho toàn TC trước khi sử dụng key
    [Arguments]     ${ma_hoa_don}    @{check_msg}
    ${resp}    Lấy thông tin hóa đơn    ${ma_hoa_don}
    should contains                  ${resp.text}                 @{check_msg}
    #check thông tin kh
#    should be equal as strings      ${resp.json()['Customer']['Name']}                              ${ten_kh}
#    should be equal as strings      ${resp.json()['Customer']['ContactNumber']}                     ${dien_thoai}
#    should be equal as strings      ${resp.json()['Customer']['Address']}                           ${dia_chi}_${phuong_xa}
    # check OrderDetails
    should be equal as strings      ${resp.json()['InvoiceDetails'][0]['Quantity']}                      ${list_so_luong_san_pham}[0]
    should be equal as numbers      ${resp.json()['InvoiceDetails'][0]['Price']}                         ${list_gia_san_pham}[0]
    should be equal as strings      ${resp.json()['InvoiceDetails'][0]['ProductCode']}                   ${ma_hh_KV}
    should contain      ${resp.json()['InvoiceDetails'][0]['ProductName']}                   ${ten_hh_KV}
    ${SubTotal}    evaluate         ${list_gia_san_pham}[0]*${list_so_luong_san_pham}[0]
    should be equal as numbers      ${resp.json()['InvoiceDetails'][0]['SubTotal']}                         ${SubTotal}
    #check DeliveryDetail
    should be equal as strings      ${resp.json()['InvoiceDelivery']['Receiver']}                    ${ten_kh}
    should be equal as strings      ${resp.json()['InvoiceDelivery']['Address']}                     ${dia_chi}_${phuong_xa}
    should be equal as strings      ${resp.json()['InvoiceDelivery']['ContactNumber']}               ${dien_thoai}

Kiểm tra thông tin giao hàng
    [Arguments]      ${ma_dh}     ${expect_key}    @{msg_check}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra trạng thái giao trong thông tin giao hàng    ${ma_dh}     ${expect_key}     @{msg_check}

Update trạng thái hóa đơn
    [Arguments]      ${ma_dh}    ${status}
    Update order status thr API                                     ${shopee_shop}   ${ma_dh}    ${status}
    Call shopee webhook create order                                ${ma_dh}           ${status}

Kiêm tra Status Value hóa đơn
    [Arguments]     ${ma_hoa_don}     @{msg}
    ${retry_1}    evaluate     ${retry}-1
    FOR     ${i}    IN RANGE     ${retry}
        ${resp}    Lấy thông tin hóa đơn   ${ma_hoa_don}
         ${check}    run keyword and return status      should contains     ${resp.text}     @{msg}
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'    sleep     ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL     sai Status Value
   END

Chờ đến khi hóa đơn tạo thành công
    [Arguments]     ${ma_hoa_don}
    ${retry_1}    evaluate     ${retry}-1
    FOR     ${i}    IN RANGE     ${retry}
        ${check}    run keyword and return status     Get invoice id   ${ma_hoa_don}
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'    sleep     ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL    Không tạo được đơn '${ma_hoa_don}'
   END

Kiểm tra đơn hàng shopee ở tab đã hủy
    [Arguments]     ${ma_dh}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra đơn hàng ở tab đã hủy    ${ma_dh}

Kiểm tra Lịch sử đồng bộ
    [Arguments]     @{noi_dung}
    run keyword and warn on failure     Kiểm tra nội dung đồng bộ trên lịch sử thao tác    @{noi_dung}

Kiểm tra thông tin đơn hàng
    [Documentation]     Keyword đi kèm tạo đơn đặt hàng, phải tạo các biến kiểm tra cho toàn TC trước khi sử dụng key
    [Arguments]     ${ma_dh}            @{check_msg}
    ${resp}    Lấy thông tin đơn đặt hàng    ${ma_dh}
    should contains                  ${resp.text}                 @{check_msg}
    #check thông tin kh
#    should be equal as strings      ${resp.json()['Customer']['Name']}                              ${ten_kh}
#    should be equal as strings      ${resp.json()['Customer']['ContactNumber']}                     ${dien_thoai}
#    should be equal as strings      ${resp.json()['Customer']['Address']}                           ${dia_chi}_${phuong_xa}
    # check OrderDetails
    should be equal as strings      ${resp.json()['OrderDetails'][0]['Quantity']}                      ${list_so_luong_san_pham}[0]
    should be equal as numbers      ${resp.json()['OrderDetails'][0]['Price']}                         ${list_gia_san_pham}[0]
    should be equal as strings      ${resp.json()['OrderDetails'][0]['ProductCode']}                   ${ma_hh_KV}
    should contain      ${resp.json()['OrderDetails'][0]['ProductName']}                   ${ten_hh_KV}
    #check DeliveryDetail
    should be equal as strings      ${resp.json()['DeliveryDetail']['Receiver']}                    ${ten_kh}
    should be equal as strings      ${resp.json()['DeliveryDetail']['Address']}                     ${dia_chi}_${phuong_xa}
    should be equal as strings      ${resp.json()['DeliveryDetail']['ContactNumber']}               ${dien_thoai}

Tạo list biến đầu vào cho đơn hàng
    [Documentation]     Key này sẽ tạo cho ta 1 list gồm các giá trị truyền vào: ví dụ list1 = {1, 4, 8, d, f} để tạo biến cho toàn TC
    [Arguments]     ${ten_list}    @{gia_tri}
    ${list1}     create list     @{gia_tri}
    set test variable    ${${ten_list}}     ${list1}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
    run keyword if     	'${check}' == 'False'     run keyword and ignore error     Xóa mapping HH Shopee bằng sản phẩm trên sàn      ${shopee_shop}    ${sku_sp_san}
    run keyword if     	'${check}' == 'False'     API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee      ${sku_sp_san}    ${ma_hh_KV}

Tạo biến hàng hóa sàn và KV
    [Arguments]     ${sku_hh_san}    ${ma_hh_KV}    ${ten_hh_KV}    ${ten_bien_sku}=sku_hh_san    ${ten_sp_san}=ten_hh_san
    set test variable     ${${ten_bien_sku}}    ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${sku_hh_san}
    ${ten_hh_san}    get value from json     ${resp.json()}     $.Data..ItemName
    set test variable     ${${ten_sp_san}}     ${ten_hh_san}[0]
    set test variable     ${ma_hh_KV}    ${ma_hh_KV}
    set test variable     ${ten_hh_KV}    ${ten_hh_KV}

Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}   ${identity_id}    Get shopee channel id and identitykey id thr API      ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_shopee}      ${shopee_product_sku}   ${kv_product_sku}
    Run keyword and ignore error    Delete product mapping shopee thr API            ${shopee_shop}   ${shopee_product_sku}
    Mapping product with shopee thr API              ${shopee_shop}   ${shopee_product_sku}  ${kv_product_sku}

Tạo đơn đặt hàng trên sàn shopee
    [Arguments]    ${input_shop_shopee}     ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     ${tro_gia_shopee}=0
    ${info}    create order Shopee     ${input_shop_shopee}  ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     tro_gia_shopee=${tro_gia_shopee}
    ${get_ma_dh_shopee}     get from dictionary    ${info}     ma_dh_shopee
    ${item_id}              get from dictionary    ${info}     item_id
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${ma_dh_kv}   Catenate    DHSPE_${get_ma_dh_shopee}
    ${ma_kh}      Catenate    KHSPE${get_ma_dh_shopee} - ${ten_kh}
    ${ma_hd}      catenate    HDSPE_${get_ma_dh_shopee}
    set test variable   ${ma_dh}        ${get_ma_dh_shopee}
    set test variable   ${ma_dh_kv}     ${ma_dh_kv}
    set test variable   ${ma_hd}        ${ma_hd}
    set test variable   ${get_item_id}  ${item_id}
    set test variable   ${ma_kh}        ${ma_kh}
    set test variable   ${ten_kh}       ${ten_kh}
    set test variable   ${dien_thoai}   ${dien_thoai}
    set test variable   ${dia_chi}      ${dia_chi}
    set test variable   ${phuong_xa}    ${phuong_xa}
    log to console     Check mã đơn hàng ${ma_dh}
    Tạo thông tin giao hàng                                         ${shopee_shop}     ${ma_dh}
    Call shopee webhook create order                                ${ma_dh}           READY_TO_SHIP

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Chuyển trạng thái hóa đơn
    [Arguments]    ${shopee_shop}  ${input_ma_dh}  ${input_order_status}    ${logistics_status}
    Update order status Shopee thr API              ${shopee_shop}   ${input_ma_dh}    ${input_order_status}   ${logistics_status}

Thay đổi trạng thái hóa đơn
    [Arguments]     ${shopee_shop}  ${input_ma_dh}  ${input_order_status}  ${logistics_status}
    Update logistics status Shopee thr API          ${input_ma_dh}    ${input_order_status}  ${logistics_status}