*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Api/Pos_Online/api_facebook_pos.robot
Resource           ../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource           ../../../Api/Mobile/api_facebook_hoi_thoai.robot
Resource           ../../../Api/Facebook/api_chuong_trinh_khuyen_mai.robot
Resource           ../../../Api/api_thietlap.robot

Suite Setup        Run keywords     Get BearerToken as suite variable    admin
...                AND
...                Kiểm tra hàng hóa KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}

*** Variables ***
${page_fb_1}                Thời trang công sở
${page_fb_2}                U là trời.
${product_code_fbpos}       AutoFBPosProduct
${page_fb_3}                Page xteam test bussiness
*** Test Cases ***
Check khuyến mại mua hàng tặng hàng và thêm dòng cho hàng KM
    [Tags]    KOL-18697
    Kiểm tra chương trình khuyến mại theo hình thức mua hàng tặng hàng đã tồn tại    test 123456
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật/tắt khuyến mại và tùy chọn chi tiết sử dụng tính năng khuyến mại
    

*** Keywords ***
Kiểm tra chương trình khuyến mại theo hình thức mua hàng tặng hàng đã tồn tại
    [Arguments]    ${campaign_name}    ${campaign_code}=random     ${is_fixed_quantity}=false
    ${response}    Lấy thông tin chương trình khuyến mại       ${campaign_name}
    ${total}     get value from json    ${response.json()}      $..Total
    ${check}      run keyword and return status     should be true      '${total}[0]'!='0'
    run keyword if    '${check}'=='False'    Tạo chương trình khuyến mại theo hình thức mua hàng tặng hàng      ${campaign_name}    ${campaign_code}     ${is_fixed_quantity}=false

