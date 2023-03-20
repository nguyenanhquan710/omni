*** Settings ***
Resource           khuyen_mai_lodate_kw.robot

Suite Setup        Run keywords     Get BearerToken as suite variable    admin
...                AND    Kiểm tra hàng hóa lodate KV đã được tạo        ${product_code_fbpos}      ${product_code_fbpos}     ten_lo=${ten_lo}
...                AND    Kiểm tra hàng hóa lodate KV đã được tạo        ${hh_lodate_km_1}          ${hh_lodate_km_1}         ten_lo=${ten_lo}
*** Variables ***
${product_code_fbpos}               AutoFBPosProductLodate
${hh_lodate_km_1}                   hhlodatekm1
${page_fb_1}                        Thời trang công sở
${ten_lo}                           ABC
${so_luong_ban}                     1
${ten_ctkm_mua_hang_tang_hang}      test 123456
${ctkm_mua_2_hhA_giam_10%_hhB}      mua 2 hhA giảm giá hhB
${ctkm_gia_ban_theo_sl_mua}         CTKM giá bán theo số lượng mua

*** Test Cases ***
Check Khuyến mại Mua hàng giảm giá hàng lô. Với hàng được tặng là 1 hàng hóa cụ thể
    [Tags]     KOL-18749     fb-pos-api      system      dev    live
    Kiểm tra hàng hóa lodate KV đã được tạo             ${ma_hh_lodate_1}       ${ten_hh_lodate_1}          ten_lo=Lô A
    Kiểm tra hàng hóa lodate KV đã được tạo             ${ma_hh_lodate_2}       ${ten_hh_lodate_2}          ten_lo=Lô A
    Kiểm tra chương trình khuyến mãi KOL-18749 hợp lệ                           ${campaign_name_18749}      ${campaign_code_18749}
    Tạo hóa đơn với chương trình khuyến mại KOL-18749       ${social_id}        ${page_id}                  ${campaign_code_18749}
    ...                                                 ${ma_hh_lodate_1}       ${ma_hh_lodate_2}           2
    Kiểm tra thông tin hóa đơn                          ${ma_hoa_don}           "DiscountRatio":10          ${ma_hh_lodate_1}       ${ma_hh_lodate_2}

Check CTKM hóa đơn giảm giá hàng với hàng km có nhiều dòng
    [Tags]        KOL-18737     fb-pos-api      system      dev    live
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật/tắt khuyến mại và tùy chọn chi tiết sử dụng tính năng khuyến mại        use_promotion=${true}    use_promotion_combine=${true}
                                                                     ...        use_promotion_for_order=${true}    use_auto_promotion_for_invoice=${true}
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_hh_lodate_3}       ${ten_hh_lodate_3}          gia_ban=150000     ten_lo=Lô B
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_hh_lodate_4}       ${ten_hh_lodate_4}          gia_ban=120000     ten_lo=Lô C
    Kiểm tra chương trình khuyến mãi KOL-18737 hợp lệ       CTKM 18737 km nhiều dòng       CTKM18737code
    Tạo hóa đơn với chương trình khuyến mại KOL-18737       ${social_id}     ${page_id}     CTKM18737code    ${ma_hh_lodate_3}     ${ma_hh_lodate_4}    2
    Kiểm tra thông tin hóa đơn                              ${ma_hoa_don}           "DiscountRatio":20          ${ma_hh_lodate_3}       ${ma_hh_lodate_4}

Check CTKM hóa đơn tặng hàng với hàng tặng km có nhiều dòng
    [Tags]     KOL-18736     fb-pos-api      system      dev    live
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật/tắt khuyến mại và tùy chọn chi tiết sử dụng tính năng khuyến mại        use_promotion=${true}    use_promotion_combine=${true}
                                                                     ...        use_promotion_for_order=${true}    use_auto_promotion_for_invoice=${true}
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_hh_lodate_5}       ${ten_hh_lodate_5}          gia_ban=110000     ten_lo=Lô B
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_hh_lodate_6}       ${ten_hh_lodate_6}          gia_ban=8000     ten_lo=Lô C
    Kiểm tra chương trình khuyến mãi KOL-18736 hợp lệ       CTKM 18736 hóa đơn hàng tặng hàng    CTKM18736
    Tạo hóa đơn với chương trình khuyến mại KOL-18736       ${social_id}     ${page_id}     CTKM18736    ${ma_hh_lodate_5}    ${ma_hh_lodate_6}    4     2
    Kiểm tra thông tin hóa đơn                              ${ma_hoa_don}           "TotalQuantity":6          "PaidAmount":440000     ${ma_hh_lodate_3}       ${ma_hh_lodate_4}

Check CTKM giá bán theo số lượng mua (theo điều kiên giảm giá hh) với hàng hóa nhiều dòng
    [Tags]     KOL-18716     fb-pos-api      system      dev    live
    Bật/tắt khuyến mại và tùy chọn chi tiết sử dụng tính năng khuyến mại        use_promotion=${true}    use_promotion_combine=${true}
                                                                     ...        use_promotion_for_order=${true}    use_auto_promotion_for_invoice=${false}
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_hh_lodate_7}       ${ten_hh_lodate_7}          gia_ban=110000     ten_lo=Lô B
    Kiểm tra chương trình khuyến mãi KOL-18716 hợp lệ       CTKM 18716 giảm giá theo số lượng mua    CTKM18716
    Tạo hóa đơn với chương trình khuyến mại KOL-18716       ${social_id}     ${page_id}     CTKM18736    ${ma_hh_lodate_5}    ${ma_hh_lodate_6}    4     2
    Kiểm tra thông tin hóa đơn                              ${ma_hoa_don}    "DiscountRatio":20     "TotalQuantity":3      ${ma_hh_lodate_7}

Check khuyến mại mua hàng tặng hàng và thêm dòng cho hàng KM
    [Tags]    KOL-18697     fb-pos-api      system
    Kiểm tra chương trình khuyến mại theo hình thức mua hàng tặng hàng đã tồn tại        ${ten_ctkm_mua_hang_tang_hang}
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật/tắt khuyến mại và tùy chọn chi tiết sử dụng tính năng khuyến mại
    Tạo đơn hàng khuyến mại mua hàng tặng hàng khách lẻ và thêm dòng cho hàng KM         ${ten_ctkm_mua_hang_tang_hang}    ${product_code_fbpos}     ${hh_lodate_km_1}    2

Check CTKM mua hàng giảm giá hàng với hàng km có nhiều dòng
    [Tags]    KOL-18738     fb-pos-api      system
    Kiểm tra chương trình khuyến mại theo hình thức mua 2 hàng lô A được giảm 10% 2 hàng lô B đã tồn tại       ${ctkm_mua_2_hhA_giam_10%_hhB}
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật/tắt khuyến mại và tùy chọn chi tiết sử dụng tính năng khuyến mại
    Tạo đơn hàng khách lẻ khuyến mại mua hàng giảm giá hàng với hàng KM có nhiều dòng     ${ctkm_mua_2_hhA_giam_10%_hhB}    ${product_code_fbpos}     ${hh_lodate_km_1}

Check CTKM giá bán theo số lượng mua ( Theo điều kiên giá bán hàng hóa) với hàng hóa 1 dòng
    [Tags]    KOL-18713     fb-pos-api      system
    Kiểm tra chương trình khuyến mại giá bán theo số lượng mua đã tồn tại       ${ctkm_gia_ban_theo_sl_mua}
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật/tắt khuyến mại và tùy chọn chi tiết sử dụng tính năng khuyến mại        use_auto_promotion_for_invoice=false
    Tạo đơn hàng khuyến mại giá bán hàng hóa theo số lượng mua                  ${ctkm_gia_ban_theo_sl_mua}    ${product_code_fbpos}