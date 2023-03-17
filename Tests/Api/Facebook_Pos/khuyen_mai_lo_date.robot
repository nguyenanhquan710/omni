*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Api/Pos_Online/api_facebook_pos.robot
Resource           ../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource           ../../../Api/Mobile/api_facebook_hoi_thoai.robot
Resource           ../../../Api/Facebook/api_chuong_trinh_khuyen_mai.robot
Resource           ../../../Api/api_thietlap.robot
Resource           ../../../Api/api_don_hang_facebook_pos.robot
Resource           khuyen_mai_lodate_kw.robot

Suite Setup        Run keywords     Get BearerToken as suite variable    admin
...                AND    Kiểm tra hàng hóa lodate KV đã được tạo        ${product_code_fbpos}      ${product_code_fbpos}     ten_lo=${ten_lo}
...                AND    Kiểm tra hàng hóa lodate KV đã được tạo        ${hh_lodate_km_1}          ${hh_lodate_km_1}         ten_lo=${ten_lo}
...                AND    Kiểm tra hàng hóa lodate KV đã được tạo        ${hh_lodate_km_2}          ${hh_lodate_km_2}         ten_lo=${ten_lo}
*** Variables ***
${product_code_fbpos}               AutoFBPosProductLodate
${hh_lodate_km_1}                   hhlodatekm1
${hh_lodate_km_2}                   hhlodatekm2
${page_fb_1}                        Thời trang công sở
${ten_lo}                           ABC
${so_luong_ban}                     1
${ten_ctkm_mua_hang_tang_hang}      test 123456
${ctkm_mua_2_hhA_giam_10%_hhB}      mua 2 hhA giảm giá hhB
${ctkm_gia_ban_theo_sl_mua}         CTKM giá bán theo số lượng mua

*** Test Cases ***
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