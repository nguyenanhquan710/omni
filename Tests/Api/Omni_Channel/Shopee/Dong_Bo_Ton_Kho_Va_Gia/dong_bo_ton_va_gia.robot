*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/api_lich_su_thao_tac.robot
Resource    ../../../../../Common/Lib/common_keywords.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    ../../../../Omni_Channel/Shopee/Hang_Hoa/Dong_Bo_Ton_Kho_Va_Gia/dong_bo_ton_kho_va_gia_kw.robot
Suite Setup        Login qua API
*** Variables ***
${ma_sku_shopee}     AUTOinventoryCaseShopee
${ma_sp_kv}          AUTOinventoryCase1
<<<<<<< HEAD
######### KOL_7693 ####
${sku_sp_san_kv_7693}           kol7693SHOPEEinve478
${ten_sp_KV_7693}              hh đồng bộ tồn shopee 1vsn 988
###### KOL-10181 ###
${sku_sp_01_san_10181}             10181shopeelhdiqio783
${sku_sp_02_san_10181}             kolShopee1VN10181
#####kol-10176#####
${SKU_ma_hh_san_KV}                     butbi10176combo            # tc check mapping trùng sku

####KOL-10175###
${ma_sp_kv_10175}           AUTOShopeeMapping
${ma_sp_kv1_10175}          inventory10180as
${ten_sp_kv}          AUTO mapping shopee
${ten_nhom}           auto_test

*** Test Cases ***
${id_bang_gia_chung}    0

*** Test Cases ***
[Shopee] Đồng bộ giá bán trên shopee
    [Tags]    KOL-1624  KOL-1553   shopee   smoke   system   live    dev    quick  api    price
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee
    Mapping hàng hóa trên sàn                   ${ma_sku_shopee}  ${ma_sp_kv}
    Thay đổi giá của sản phẩm                   ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Shopee thông qua API

[Shopee] Đồng bộ tồn kho trên shopee
    [Tags]    KOL-1623       shopee   smoke   system    live   dev   quick   api    inventory
    [Setup]     Kiểm tra hàng hóa KV đã được tạo            ${ma_sp_kv}          ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        shopee
    Bật đồng bộ tồn                                         shopee
    Mapping hàng hóa trên sàn                               ${ma_sku_shopee}      ${ma_sp_kv}
    Thay đổi tồn của sản phẩm                               ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Shopee thông qua API      ${ma_sku_shopee}      ${ton_moi}

[Shopee] Kiểm tra đồng bộ tồn kho Shopee sau khi thực hiện liên kết hàng hóa
    [Tags]    KOL-10171   shopee   smoke   system    live   dev   quick   api    inventory
    [Setup]     Kiểm tra hàng hóa KV đã được tạo            ${ma_sp_kv}          ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        shopee
    Bật đồng bộ tồn                                         shopee
    Mapping hàng hóa trên sàn                               ${ma_sku_shopee}      ${ma_sp_kv}
    Lấy thông tin tồn kho hh KV                             ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Shopee thông qua API      ${ma_sku_shopee}      ${ton_kho}

[Shopee] Đồng bộ giá bán trên shopee
    [Tags]    KOL-1624  shopee   smoke   system   live    dev    quick  api    price
    [Setup]    Kiểm tra hàng hóa KV đã được tạo             ${ma_sp_kv}        ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        shopee
    Bật đồng bộ giá                                         shopee
    Mapping hàng hóa trên sàn                               ${ma_sku_shopee}  ${ma_sp_kv}
    Thay đổi giá của sản phẩm                               ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Shopee thông qua API

[Shopee] Đồng bộ tồn trên shopee với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Documentation]     Mapping hh 1n, với 1 hhkv với 3hh trên sàn
    [Tags]      KOL-7693    shopee    system    live   dev     api    inventory
    Kiểm tra hàng hóa KV đã được tạo                                      ${sku_sp_san_kv_7693}        ${ten_sp_KV_7693}
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật đồng bộ tồn                                                 shopee
    Mapping hàng hóa trên sàn                                       ${sku_sp_san_kv_7693}        ${sku_sp_san_kv_7693}
    Thay đổi tồn của sản phẩm                                       ${sku_sp_san_kv_7693}
    Tính số lượng tồn khi liên kết 1 hh KV và 3 hh sàn              ${ton_moi}
    Kiểm tra lịch sử thao tác đã đồng bộ tồn                        ${sku_sp_san_kv_7693}
    Kiểm tra đồng bộ Tồn trên Shopee với liên kết 1 vs N khi mapping trùng SKU                   ${sku_sp_san_kv_7693}
#    Kiểm tra lịch sử thao tác đã đồng bộ tồn                        ${sku_sp_san_kv_7693}

[Shopee] Kiểm tra đồng bộ tồn kho Shopee 1-n bằng cách thêm liên kết hàng hóa
    [Documentation]     1: Hàng hóa SP01 có tồn kho = 4 ở KV đang liên kết với hàng hóa trùng mã bên Shopee
            ...         2: DS liên kết =>  Thêm mới liên kết hàng hóa  SP01 với hàng hóa SP02 trên sàn,    3: Kiểm tra đồng bộ tồn kho lên sàn
            ...         EXPECT: Chia tồn theo thứ tự từ trên xuống dưới trong DS liên kết, Đồng bộ tồn kho lên sàn cho các hàng hóa : SP01:2, SP02:2-Lịch sử thao tác đồng bộ
    [Tags]     KOL-10181    shopee    system    live   dev     api    inventory
    Kiểm tra hàng hóa KV đã được tạo                                              ${sku_sp_01_san_10181}       Kiểm tra đồng bộ tồn kho Shopee 1-n 789
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          ${sku_sp_01_san_10181}       ${sku_sp_01_san_10181}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_sp_02_san_10181}
    Mapping hàng hóa trên sàn                                               ${sku_sp_02_san_10181}       ${sku_sp_01_san_10181}
    Lấy thông tin tồn kho hh KV                                             ${sku_sp_01_san_10181}
    Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn                      ${ton_kho}
    Kiểm tra đồng bộ Tồn trên Shopee với liên kết 1 vs N khi mapping trùng SKU    ${sku_sp_02_san_10181}
    Kiểm tra đồng bộ Tồn trên Shopee với liên kết 1 vs N khi mapping trùng SKU    ${sku_sp_01_san_10181}
    Kiểm tra lịch sử thao tác đã đồng bộ tồn                                ${sku_sp_01_san_10181}

[Shopee] Kiểm tra đồng bộ tồn kho shopee 1-n bằng cách xóa liên kết hàng hóa
    [Documentation]    1: Hàng hóa có mã SP01 có tồn kho = 4 đang liên kết với 4 hàng hóa trên sàn lầnlượt là: SP01, SP02,SP03,SP04
                ...     2: DS liên kết => Xóa liên kết hàng hóa SP01 với hàng hóa SP04 trên sàn3: Kiểm tra đồng bộ tồn kho hàng hóa
                ...     EXPECT: Chia lại tồn kho, Lịch sử thao tác đồng bộ
    [Tags]    KOL-10180    shopee    system    live   dev     api    inventory
    #do độ phức tạp khi liên kết 1 -n nên chỉ mapping và tính đồng bộ tồn với 2 hh trên sàn - 1 hh KV
    Kiểm tra hàng hóa KV đã được tạo                                        shopee10180inven147             đồng bộ tồn shopee bằng xóa HH 78           ton=88
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          inventory10180as                shopee10180inven147
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          iven47863shopee10180            shopee10180inven147
    Lấy thông tin tồn kho hh KV                                             shopee10180inven147
    Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn                      ${ton_kho}
    #đảm bảo tồn đã chia đều cho 2 hh liên kết với KV
    Kiểm tra đồng bộ Tồn trên Shopee với liên kết 1 vs N khi mapping trùng SKU                              inventory10180as
    Kiểm tra đồng bộ Tồn trên Shopee với liên kết 1 vs N khi mapping trùng SKU                              iven47863shopee10180
    Xóa mapping HH Shopee bằng sản phẩm trên sàn                                    ${shopee_shop}          inventory10180as
    Kiểm tra đồng bộ tồn kho trên Shopee thông qua API                                            iven47863shopee10180      88

[Shopee] Kiểm tra đồng bộ tồn kho khi tắt tính năng đồng bộ tồn
    [Tags]    KOL-10178    shopee    system    live   dev     api    inventory
    [Documentation]     1: Hàng hóa A là hàng ở KV đã mapping với hàng hóa A trên sàn, 2: Thiết lập => Cập nhật kết nối Shopee => Tắt đồng bộ tồn kho
        ...             3: Danh mục hàng hóa => Cập nhật tồn kho hàng hóa = 104: Kiểm tra đồng bộ tồn lên sàn
        ...             Expected Result: Không đồng bộ tồn kho lên sàn
    Kiểm tra hàng hóa KV đã được tạo                                        shopee10180inven147             đồng bộ tồn shopee bằng xóa HH 78           ton=88
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          inventory10180as                shopee10180inven147
    Lấy thông tin tồn kho hh KV                                             shopee10180inven147
    should be equal as strings      ${ton_kho}      88
    Lấy thông tin cấu hình thiết lập                        shopee
    Tắt đồng bộ tồn                                         shopee
    Thay đổi tồn của sản phẩm                               shopee10180inven147
    Kiểm tra không đồng bộ tồn KV lên sàn                   shopee10180inven147      inventory10180as
    [Teardown]     run keywords     Thay đổi tồn của sản phẩm     shopee10180inven147    88    AND    Bật đồng bộ tồn     shopee

[Shopee] Kiểm tra không đồng bộ tồn kho với hàng combo
    [Tags]    KOL-10176    shopee    system    live   dev     api    inventory
    [Documentation]    1: Hàng hóa mã A1 là hàng combo trên KV       2: Liên kết hàng hóa với hàng trùng mã trên sàn        3: Kiểm tra đồng bộ tồn kho hàng hóa
    ...         EXPECT:    -không đồng bộ tồn kho lên sàn với hàng combo-Không có lịch sử thao tác đồng bộ
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${SKU_ma_hh_san_KV}
    Kiểm tra hàng hóa KV đã được tạo                TP01macombo10176        hàng thành phần 01 ${SKU_ma_hh_san_KV}      ton=88
    Kiểm tra hàng hóa KV đã được tạo                TP02macombo10176        hàng thành phần 02 ${SKU_ma_hh_san_KV}      ton=98
    Lấy thông tin cấu hình thiết lập                shopee
    Kiểm tra hàng combo đã được tạo                                         butbi10176combo      KT Đồng bộ tồn kho shopee 10176    TP01macombo10176      TP02macombo10176
    Tùy chỉnh đồng bộ mapping hàng hóa                              Shopee              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã mapping qua API                            ${SKU_ma_hh_san_KV}    ${SKU_ma_hh_san_KV}
    Thay đổi tồn của sản phẩm                               ${SKU_ma_hh_san_KV}
    Kiểm tra không đồng bộ tồn KV lên sàn                   ${SKU_ma_hh_san_KV}      ${SKU_ma_hh_san_KV}
    Kiểm tra lịch sử thao tác không có nội dung đồng bộ    Đồng bộ thông tin số lượng hàng hóa sẵn bán: Shopee shop: kiotviet_test2021
     ...    Số lượng sẵn bán: = Tồn kho - ${SKU_ma_hh_san_KV} thành công

[Shopee] Kiểm tra Không đồng bộ tồn kho với hàng dịch vụ
    [Documentation]     1: Hàng hóa mã B1 là hàng dịch vụ  trên KV2: Liên kết hàng hóa với hàng trùng mã trên sàn3: Kiểm tra đồng bộ tồn kho hàng hóa
#    [Tags]     KOL-10177 shopee    system    live   dev     api    inventory
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        10177SHOPEEaddService
    Kiểm tra HH dịch vụ đã được tạo                                     10177SHOPEEaddService     shopee đồng bộ tồn kho với hàng dịch vụ 10177
    Tùy chỉnh đồng bộ mapping hàng hóa                              Shopee              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã mapping qua API                            ${SKU_ma_hh_san_KV}    ${SKU_ma_hh_san_KV}
    Thay đổi tồn của sản phẩm                               ${SKU_ma_hh_san_KV}
    Kiểm tra không đồng bộ tồn KV lên sàn                   ${SKU_ma_hh_san_KV}      ${SKU_ma_hh_san_KV}

[Shopee] Kiểm tra đồng bộ tồn kho hàng hóa = cách thay đổi công thức đồng bộ số lượng bán
    [Tags]     KOL-10173    shopee    system    live   dev     api    inventory
    [Documentation]    Cập nhật kết nối => Thay đổi công thức đồng bộ số lượng bán = tồn kho - đặt hàng
        ...            Expected Result: Đồng bộ tồn kho đúng theo công thức = tồn kho - đặt hàng lên sàn
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ tồn                             shopee        2
    Mapping hàng hóa trên sàn                   ${ma_sku_shopee}  ${ma_sp_kv}
    Lấy thông tin tồn kho hh KV                 ${ma_sp_kv}
    Lấy thông tin khách hàng đặt qua API        ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Shopee theo công thức tồn kho trừ đặt hàng thông qua API

[Shopee] Kiểm tra đồng bộ tồn kho hàng hóa khi tự động xóa liên kết khi hàng hóa thay đổi
    [Tags]     KOL-10175    shopee    system    live   dev     api    inventory
    [Documentation]    Bật tự động xóa liên kết khi mã hàng thay đổi. Hàng hóa A1 đang liên kết với hàng hóa A1 trên sàn
       ...             Update mã hàng A1 thành B1 cũng trùng với hàng hóa trên sàn shopee
       ...            Expected Result: Tự động xóa mapping hàng hóa A1 với hàng A1 và mapping với hàng A2 . Đồng bộ tồn kho lên sàn
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ tồn                             shopee      1
    Tùy chỉnh đồng bộ mapping hàng hóa                   Shopee             auto_mapping_product=${True}
    Xoá hàng hoá KV qua API                              ${ma_sp_kv_10175}
    Tạo hàng hoá KV trên trang Danh mục qua API          ${ma_sp_kv_10175}      ${ten_sp_kv}    ${ten_nhom}     10000      5000      10
    Kiểm tra hàng hóa đã mapping qua API                 ${ma_sp_kv_10175}      ${ma_sp_kv_10175}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi    Shopee         auto_delete_mapping_product=${True}
    Xoá hàng hoá KV qua API                             ${ma_sp_kv1_10175}
    Cập nhật mã hàng hóa qua API      ${ma_sp_kv_10175}     pro     ${ma_sp_kv1_10175}
    Kiểm tra hàng hóa đã mapping qua API                ${ma_sp_kv1_10175}      ${ma_sp_kv1_10175}
    Lấy thông tin tồn kho hh KV                 ${ma_sp_kv1_10175}
    Kiểm tra đồng bộ tồn kho trên Shopee thông qua API      ${ma_sp_kv1_10175}        ${ton_kho}
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi    Shopee         auto_delete_mapping_product=${False}

[Shopee] Thêm hàng hóa vào bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn rồi mở đồng bộ giá bán
    [Tags]    KOL-7708    shopee     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync2        AUTOPriceSync
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      5000
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

[Shopee] Xóa hàng hóa khỏi bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7707    shopee     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync2        AUTOPriceSync
    Lấy giá của hàng hóa trên sàn tmdt          14234788610
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn       14234788610

[Shopee] Mở đồng bộ giá bán sau đó thêm hàng hóa vào bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7706    shopee     system    live   dev   quick   api
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync2        AUTOPriceSync
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      10000
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

[Shopee] Đồng bộ giá bán trên shopee với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7705    shopee     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_chung}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync2        AUTOPriceSync
    Thay đổi giá của sản phẩm       AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

[Shopee] Xóa hàng hóa khỏi bảng giá thiết lập
    [Tags]    KOL-7704    shopee     system    live   dev   quick   api
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    Lấy giá của hàng hóa trên sàn tmdt          14234788610
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn       14234788610

[Shopee] Thêm hàng hóa vào bảng giá thiết lập
    [Tags]    KOL-7703    shopee     system    live   dev   quick   api
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

[Shopee] Thay đổi bảng giá đồng bộ trên shopee
    [Tags]    KOL-7702    shopee     system    live   dev   quick   api
    Xóa hàng hóa khỏi bảng giá qua API          ${id_bang_gia_AutoPricebook}        ${id_hang_hoa_AUTOPriceSync}
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ giá                             shopee      ${id_bang_gia_AutoPricebook}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee        AUTOPriceSync1        AUTOPriceSync
    Thêm mới hàng hóa vào bảng giá qua API      ${id_bang_gia_AutoPricebook}      ${id_hang_hoa_AUTOPriceSync}
    Thay đổi giá bán theo VND trong bảng giá qua API      AutoPricebook      20000
    ${gia_moi}     Get thông tin bảng giá qua API           ${id_bang_gia_AutoPricebook}        AUTOPriceSync
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       14234788610

*** Keywords ***
[Shopee] Kiểm tra đồng bộ tồn kho với hàng combo
    [Tags]
    [Documentation]
    API thêm hàng hóa Combo với 2 hàng thành phần       combo00001     hàng test tồn combo    auto_test    macomboTP1    macomboTP2

Kiểm tra HH dịch vụ đã được tạo
    [Arguments]     ${ma_hh_service}    ${ten_hh_service}         ${nhom_hh}=auto_test
    ${get_pr_id_1}    Get product ID    ${ma_hh_combo}
    run keyword if    '${get_pr_id_1}'=='0'    add service     ${ma_hh_service}    ${ten_hh_service}    ${ten_nhom}    100000    50000

Kiểm tra lịch sử thao tác không có nội dung đồng bộ
    [Arguments]    @{message}
    ${resp}    Lấy nội dung Lịch sử thao tác trang 1 qua API
    Should not contains     ${resp}    @{message}

Kiểm tra hàng hóa đã mapping
    [Arguments]    ${sku_sp_san}    ${ma_hh_kv}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra hàng hóa đã mapping qua API
    [Arguments]    ${sku_sp_san}     ${ma_hh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã mapping    ${sku_sp_san}    ${ma_hh_kv}

Kiểm tra hàng combo đã được tạo
    [Arguments]     ${ma_hh_combo}    ${ten_hh_combo}     ${ma_hh_combo1}    ${ma_hh_combo2}    ${nhom_hh}=auto_test
    ${get_pr_id_1}    Get product ID    ${ma_hh_combo}
    run keyword if    '${get_pr_id_1}'=='0'    Add combo    ${ma_hh_combo}     ${ten_hh_combo}    ${nhom_hh}    100000    ${ma_hh_combo1}    50    ${ma_hh_combo2}    30

Kiểm tra không đồng bộ tồn KV lên sàn
    [Documentation]     thời gian kiểm tra khoảng 75s
    [Arguments]         ${ma_hh_kv}      ${sku_sp_san}
    FOR    ${i}    IN RANGE     ${retry}
        ${ton_sp_san}    Lấy thông tin tồn kho của sp trên sàn     ${sku_sp_san}
        Lấy thông tin tồn kho hh KV    ${ma_hh_kv}
        ${check}    run keyword and return status    should not be equal as strings     ${ton_kho}    ${ton_sp_san}
        run keyword if     '${check}'=='False'    fail    vẫn đồng bộ tồn lên sàn ${ton_kho}=${ton_sp_san}
        run keyword if     '${check}'=='True'       Sleep    ${retry_interval}
        exit for loop if      '${i}'=='3'
    END

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH shopee bằng sản phẩm trên sàn     ${shopee_shop}    ${sku_sp_san}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
    run keyword if     	'${check}' == 'False'     API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee      ${sku_sp_san}    ${ma_hh_KV}

Kiểm tra lịch sử thao tác đã đồng bộ tồn
    [Arguments]     ${ma_sp_kv}
    FOR    ${i}    IN RANGE    ${retry}
        ${resp}    Lấy nội dung Lịch sử thao tác trang 1 qua API
        FOR    ${j}    IN    @{sl_ton}
            ${check}    run keyword and return status     should contains     ${resp.text}    ${ma_sp_kv} thành công: SL sẵn bán: ${j}
            exit for loop if     ${check}
        END
        run keyword if    '${check}'=='False'        sleep     ${retry_interval}
        exit for loop if     ${check}
        run keyword if     '${i}'=='4'    fail    chưa đồng bộ tồn
    END

Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn
    [Arguments]     ${tong_ton}
    ${ton_2}    evaluate    ${tong_ton}//2
    ${ton_1}    evaluate     ${tong_ton}-${ton_2}
    @{sl_ton}    create list     ${ton_1}    ${ton_2}
    set test variable    @{sl_ton}    @{sl_ton}

Tính số lượng tồn khi liên kết 1 hh KV và 3 hh sàn
    [Arguments]     ${tong_ton}
    ${ton_3}    evaluate    ${tong_ton}//3
    ${ton_2}    evaluate    (${tong_ton}-${ton_3})//2
    ${ton_1}    evaluate     ${tong_ton}-(${ton_3}+${ton_2})
    @{sl_ton}    create list     ${ton_1}    ${ton_2}    ${ton_3}
    set test variable    @{sl_ton}    @{sl_ton}

Kiểm tra đồng bộ Tồn trên Shopee với liên kết 1 vs N khi mapping trùng SKU
    [Arguments]      ${ma_sku_shopee}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${ma_sku_shopee}
    @{item_id}    get value from json     ${resp.json()}    $.Data..ItemId
    FOR    ${item}    IN     @{item_id}
        FOR    ${i}    IN RANGE     10    #${retry}
            ${response}     Get item information via shopee api     ${item}
            log     ${response.json()['item']['stock']}
            ${check}    run keyword and return status     list should contain value    ${sl_ton}    ${response.json()['item']['stock']}
            run keyword if    '${check}'=='False'    sleep      15    #${retry_interval}
            exit for loop if     ${check}
            run keyword if     '${i}'=='9'    fail    chưa đồng bộ tồn "${sl_ton} not contain ${response.json()['item']['stock']}"
        END
    END

Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}    ${identitykey_id}  Get shopee channel id and identitykey id thr API    ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_shopee}      ${ma_sp_kv}
    Run keyword and ignore error            wait until keyword succeeds    3x   5s  Delete product mapping shopee thr API            ${shopee_shop}   ${ma_sku_shopee}
    Mapping product with shopee thr API     ${shopee_shop}   ${ma_sku_shopee}  ${ma_sp_kv}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}                  generate random string      6   [NUMBERS]
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}     ${ton}=random
    ${tinh_ton}                  generate random string      3   [NUMBERS]123456789
    ${ton_moi}    set variable if     '${ton}'!='random'     ${ton}    ${tinh_ton}
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Kiểm tra đồng bộ giá trên Shopee thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Shopee

Kiểm tra đồng bộ giá trên Shopee
    [Arguments]     ${item_id}=${ma_sku_shopee}
    ${get_map_id}   ${get_item_id}   ${get_parent_item_id}     Get map id, item id, parent item id in Shopee by item sku thr API     ${shopee_shop}    ${item_id}
    ${response}     Get item information via shopee api     ${get_item_id}
    should be equal as numbers   ${response.json()['item']['price']}  ${gia_moi}

Kiểm tra đồng bộ tồn kho trên Shopee thông qua API
    [Arguments]     ${item_id}=${ma_sku_shopee}    ${ton}=${ton_moi}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Shopee    ${item_id}    ${ton}

Kiểm tra đồng bộ tồn kho trên Shopee
    [Arguments]     ${item_id}=${ma_sku_shopee}    ${ton}=${ton_moi}
    ${get_map_id}   ${get_item_id}   ${get_parent_item_id}     Get map id, item id, parent item id in Shopee by item sku thr API     ${shopee_shop}    ${item_id}
    ${response}     Get item information via shopee api     ${get_item_id}
    Log    ${response.json()['item']['stock']}
    should be equal as numbers    ${response.json()['item']['stock']}   ${ton}

Kiểm tra đồng bộ tồn kho trên Shopee theo công thức tồn kho trừ đặt hàng thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Shopee theo công thức tồn kho trừ đặt hàng

Kiểm tra đồng bộ tồn kho trên Shopee theo công thức tồn kho trừ đặt hàng
    [Arguments]     ${item_id}=${ma_sku_shopee}
    ${ton_tru_dat}   evaluate  ${ton_kho}-${KH_dat}
    ${get_map_id}   ${get_item_id}   ${get_parent_item_id}     Get map id, item id, parent item id in Shopee by item sku thr API     ${shopee_shop}    ${item_id}
    ${response}     Get item information via shopee api     ${get_item_id}
    Log    ${response.json()['item']['stock']}
    should be equal as numbers    ${response.json()['item']['stock']}   ${ton_tru_dat}
