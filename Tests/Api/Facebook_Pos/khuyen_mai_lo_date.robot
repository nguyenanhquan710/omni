*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Api/Pos_Online/api_facebook_pos.robot
Resource           ../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource           ../../../Api/Mobile/api_facebook_hoi_thoai.robot
Resource           ../../../Api/Facebook/api_chuong_trinh_khuyen_mai.robot
Resource           ../../../Api/api_thietlap.robot
Resource           ../../../Api/api_don_hang_facebook_pos.robot

Suite Setup        Run keywords     Get BearerToken as suite variable    admin
...                AND
...                Kiểm tra hàng hóa KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}

*** Variables ***
${product_code_fbpos}               AutoFBPosProductLodate
${hh_lodate_km_1}                   hhlodatekm1
${hh_lodate_km_2}                   hhlodatekm2
${page_fb_1}                        Thời trang công sở
${ten_lo}                           ABC
${so_luong_ban}                     1
${ten_ctkm_mua_hang_tang_hang}      test 123456

*** Test Cases ***
Check khuyến mại mua hàng tặng hàng và thêm dòng cho hàng KM
    [Tags]    KOL-18697     fb-pos-api      system
    Kiểm tra chương trình khuyến mại theo hình thức mua hàng tặng hàng đã tồn tại        ${ten_ctkm_mua_hang_tang_hang}
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật/tắt khuyến mại và tùy chọn chi tiết sử dụng tính năng khuyến mại
#    Kiểm tra hàng hóa lodate KV đã được tạo                                             ${product_code_fbpos}      ${product_code_fbpos}     ten_lo=${ten_lo}
#    Kiểm tra hàng hóa lodate KV đã được tạo                                             ${hh_lodate_km_1}          ${hh_lodate_km_1}         ten_lo=${ten_lo}
#    Kiểm tra hàng hóa lodate KV đã được tạo                                             ${hh_lodate_km_2}          ${hh_lodate_km_2}         ten_lo=${ten_lo}
    Tạo đơn hàng khuyến mại mua hàng tặng hàng khách lẻ và thêm dòng cho hàng KM         ${ten_ctkm_mua_hang_tang_hang}    ${product_code_fbpos}     ${hh_lodate_km_1}    2

*** Keywords ***
Kiểm tra chương trình khuyến mại theo hình thức mua hàng tặng hàng đã tồn tại
    [Arguments]    ${campaign_name}    ${campaign_code}=random     ${is_fixed_quantity}=false
    ${response}    Lấy thông tin chương trình khuyến mại       ${campaign_name}
    ${total}     get value from json    ${response.json()}      $..Total
    ${check}      run keyword and return status     should be true      '${total}[0]'!='0'
    run keyword if    '${check}'=='False'    Tạo chương trình khuyến mại theo hình thức mua hàng tặng hàng      ${campaign_name}    ${campaign_code}     ${is_fixed_quantity}=false