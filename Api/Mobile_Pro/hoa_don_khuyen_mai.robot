*** Settings ***
Resource          ../api_access.robot
Resource          ../Pos_Online/api_facebook_pos.robot
Resource          ../../Common/Prepare/Hang_hoa/Sources/thietlap.robot
Resource          ../Facebook/api_chuong_trinh_khuyen_mai.robot
Resource          ../api_dathang.robot
*** Variables ***
*** Keywords ***
Lấy chi tiết hóa đơn
    [Documentation]    Chú ý chỉ lấy đc ds 20 đơn hàng mới nhất trong DS đơn
    [Arguments]    ${ma_hoa_don}
    ${resp}    Lấy danh sách hóa đơn trong DS đơn hàng
    ${id_lst}    get value from json    ${resp.json()}     $..Data[?(@.Code=='${ma_hoa_don}')].Id
    ${id_don_hang}    set variable    ${id_lst}[0]
    ${path}    set variable    /orders/${id_don_hang}?Includes=User%2CBranch%2CSeller%2CCustomer
    ${headers}    Create Dictionary      Authorization=${bearertoken}     branchid=${BRANCH_ID}    Content-type=application/json     retailer=${RETAILER_NAME}    App=iOS-fbpos-1.58.0
    Create Session    lolo1     ${API_URL_MOBILE}    headers=${headers}    verify=True      timeout=${timeout}     max_retries=${max_retries}
    ${response}     Get Request    lolo1      ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Lấy danh sách hóa đơn trong DS đơn hàng
    [Documentation]     Chỉ lấy được 20 đơn hàng mới nhất trong danh sách đơn
    ${date1}     get current date     result_format=%Y-%m-%d
    ${date2}    subtract time from date       	 ${date1}     	7days      result_format=%Y-%m-%d
    ${path}    set variable    /Orders?BranchIds=${BRANCH_ID}&EndDate=${date1}T23%3A59%3A59&ForManageScreen=1&IncludeOrderDetails=1&Includes=Customer%2CPayments&SearchKey=&StartDate=${date2}T00%3A00%3A00&Status=1%2C5%2C2%2C3&Top=20&orderby=-PurchaseDate&skip=0
    ####
    ${headers}    Create Dictionary      Authorization=${bearertoken}     branchid=${BRANCH_ID}    Content-type=application/json     retailer=${RETAILER_NAME}    App=iOS-fbpos-1.58.0
    Create Session    lolo1     ${API_URL_MOBILE}    headers=${headers}    verify=True      timeout=${timeout}     max_retries=${max_retries}
    ${response}     Get Request    lolo1      ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Get Sale Channel Id
    [Arguments]    ${ten_kenh_ban}
    ${headers}    Create Dictionary      Authorization=${bearertoken}     branchid=${BRANCH_ID}    Content-type=application/json     retailer=${RETAILER_NAME}
    Create Session    lolo1     ${URL}   headers=${headers}    verify=True      timeout=${timeout}     max_retries=${max_retries}
    ${response}     Get Request    lolo1      /api/salechannel
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${Sale_channel_id}    Get Data From Response Json      ${response.json()}     $..Data[?(@.Name=='${ten_kenh_ban}')].Id
    [Return]    ${Sale_channel_id}

Lấy thông tin khách hàng FB theo SocialId
    [Arguments]      ${page_id}      ${social_id}
    ${path}     set variable    /customers/findbysocialid?PageIdFacebook=${page_id}&SocialIds=${social_id}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-type=application/json   Retailer=${RETAILER_NAME}    App=iOS-fbpos-1.58.0
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    ${path}    headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]     ${resp}

Tạo hóa đơn với CTKM giảm giá hóa đơn theo VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
#    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    get user id
    ## tt hàng hóa mua
    ${sp_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${product_id}    set variable      ${sp_inf['Data'][0]['ProductId']}
    ${base_price}    set variable      ${sp_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['Discount']}
    #Tính tiền
    ${tien_hang_truoc_km}    evaluate     (${base_price}*${so_luong_hh})
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${discount}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     set variable     {"Invoice":{"Discount":${discount},"CustomerId":${cust_id},"TotalInvoice":${tien_hang},"Total":${tien_hang},"BranchId":${BRANCH_ID},"SoldById":${sold_id},"InvoicePromotions":[{"PromotionInfo":"${promotion_name}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":0,"Type":1,"DiscountRatio":0,"PromotionId":${promotion_id},"SalePromotionId":${sale_id},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":0,"PrintPromotionInfo":"${promotion_name}","AttachedProducts":[],"Discount":${discount},"RelatedCategoryIds":"","PromotionName":"${promotion_name}","ProductQty":0}],"TotalPaymentInvoice":${tien_hang},"PriceBookId":0,"UsingCod":0,"FromFbPos":true,"PaymingAmount":${tien_hang},"SaleChannelId":${sale_ch_id},"InvoiceDetails":[{"ProductCode":"${ma_hh_mua}","Price":${base_price},"IsMaster":true,"ProductId":${product_id},"Uuid":"51${ui_id}ec34","Quantity":${so_luong_hh},"OrderDetailId":0,"Discount":0,"IsBatchExpireControl":false}],"Payments":[{"Method":"Transfer","Amount":${tien_hang},"Id":-1}],"Uuid":"04${ui_id}de0"}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn với CTKM giảm giá hóa đơn theo % với hh thường 2 dòng
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua_1}    ${ma_hh_mua_2}     ${so_luong_hh}    ${promotion_code}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ui_id}    generate random string     12    [NUMBERS]
#   ### Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    get user id
    ## tt hàng hóa mua 1
    ${sp_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${product_id}    set variable      ${sp_inf['Data'][0]['ProductId']}
    ${base_price}    set variable      ${sp_inf['Data'][0]['BasePrice']}

    ## tt hàng hóa mua 2
    ${sp_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${product_id}    set variable      ${sp_inf['Data'][0]['ProductId']}
    ${base_price}    set variable      ${sp_inf['Data'][0]['BasePrice']}

    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['Discount']}
    #Tính tiền
    ${tien_hang_truoc_km}    evaluate     (${base_price}*${so_luong_hh})
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${discount}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     set variable     {"Invoice":{"Discount":${discount},"CustomerId":${cust_id},"TotalInvoice":${tien_hang},"Total":${tien_hang},"BranchId":${BRANCH_ID},"SoldById":${sold_id},"InvoicePromotions":[{"PromotionInfo":"${promotion_name}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":0,"Type":1,"DiscountRatio":0,"PromotionId":${promotion_id},"SalePromotionId":${sale_id},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":0,"PrintPromotionInfo":"${promotion_name}","AttachedProducts":[],"Discount":${discount},"RelatedCategoryIds":"","PromotionName":"${promotion_name}","ProductQty":0}],"TotalPaymentInvoice":${tien_hang},"PriceBookId":0,"UsingCod":0,"FromFbPos":true,"PaymingAmount":${tien_hang},"SaleChannelId":${sale_ch_id},"InvoiceDetails":[{"ProductCode":"${ma_hh_mua}","Price":${base_price},"IsMaster":true,"ProductId":${product_id},"Uuid":"51${ui_id}ec34","Quantity":${so_luong_hh},"OrderDetailId":0,"Discount":0,"IsBatchExpireControl":false}],"Payments":[{"Method":"Transfer","Amount":${tien_hang},"Id":-1}],"Uuid":"04${ui_id}de0"}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}