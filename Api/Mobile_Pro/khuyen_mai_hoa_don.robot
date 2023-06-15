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
    ${path}    set variable    /invoices/${id_don_hang}?Includes=Customer%2CInvoiceDetails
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
    ${path}    set variable    /invoices?BranchIds=${BRANCH_ID}&EndDate=${date1}T23%3A59%3A59&ExcludeSummary=1&IncludeInvoiceDetails=1&Includes=Customer&IsReturnAllData=0&SearchKey=&StartDate=${date2}T00%3A00%3A00&Status=3%2C1&Top=20&orderby=-PurchaseDate&skip=0
    ####
    ${headers}    Create Dictionary      Authorization=${bearertoken}     branchid=${BRANCH_ID}    Content-type=application/json     retailer=${RETAILER_NAME}    App=iOS-fbpos-1.58.0
    Create Session    lolo1     ${API_URL_MOBILE}    headers=${headers}    verify=True      timeout=${timeout}     max_retries=${max_retries}
    ${response}     Get Request    lolo1      ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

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
    [Documentation]    ${so_luong_hh} Của hàng hóa 1 bằng với ${so_luong_hh} của hàng hóa 2, (2 sản phẩm mua với số lượng bằng nhau)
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
    ${sp_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua_1}
    ${product_id_1}    set variable      ${sp_inf['Data'][0]['ProductId']}
    ${base_price_1}    set variable      ${sp_inf['Data'][0]['BasePrice']}
    ## tt hàng hóa mua 2
    ${sp_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua_2}
    ${product_id_2}    set variable      ${sp_inf['Data'][0]['ProductId']}
    ${base_price_2}    set variable      ${sp_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_ratio}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['DiscountRatio']}
    #Tính tiền
    ${tien_hang_truoc_km}    evaluate     (${base_price_1}+${base_price_2})*${so_luong_hh}
    ${tien_km}    evaluate    (${discount_ratio}*${tien_hang_truoc_km})/100
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${tien_km}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     set variable     {"Invoice":{"BranchId":${BRANCH_ID},"Uuid":"398${ui_id}0","UsingCod":0,"SoldById":${sold_id},"TotalInvoice":${tien_hang},"Payments":[{"Method":"Transfer","Id":-1,"Amount":${tien_hang}}],"InvoicePromotions":[{"PromotionInfo":"${promotion_name}","InvoiceValue":5,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":0,"Type":1,"DiscountRatio":${discount_ratio},"PromotionId":${promotion_id},"SalePromotionId":${sale_id},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":0,"PrintPromotionInfo":"${promotion_name}","AttachedProducts":[],"Discount":${tien_km},"RelatedCategoryIds":"","PromotionName":"${promotion_name}","ProductQty":0}],"Total":${tien_hang},"PriceBookId":0,"FromFbPos":true,"Discount":${tien_km},"SaleChannelId":${sale_ch_id},"PaymingAmount":${tien_hang},"CustomerId":${cust_id},"TotalPaymentInvoice":${tien_hang},"InvoiceDetails":[{"OrderDetailId":0,"ProductId":${product_id_1},"Discount":0,"Price":${base_price_2},"IsBatchExpireControl":false,"IsMaster":true,"Uuid":"10${ui_id}bf2","Quantity":${so_luong_hh},"ProductCode":"${ma_hh_mua_1}"},{"ProductCode":"${ma_hh_mua_2}","Discount":0,"ProductId":${product_id_2},"IsMaster":true,"OrderDetailId":0,"Price":${base_price_2},"Uuid":"${ui_id}c578d7","Quantity":${so_luong_hh},"IsBatchExpireControl":false}]}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn áp dụng gộp 2 chương trình khuyến mại hóa đơn % và VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code_1}     ${promotion_code_2}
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
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['Discount']}
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_ratio_2}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['DiscountRatio']}
    #Tính tiền
    ${tien_hang_truoc_km}    evaluate     (${base_price}*${so_luong_hh})
    ${khuyem_mai_2}    evaluate     (${tien_hang_truoc_km}*${discount_ratio_2})/100
    ${chiet_khau}     evaluate      ${discount_1}+${khuyem_mai_2}
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${chiet_khau}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     set variable     {"Invoice":{"FromFbPos":true,"TotalPaymentInvoice":${tien_hang},"TotalInvoice":${tien_hang},"Payments":[{"Amount":${tien_hang},"Id":-1,"Method":"Transfer"}],"Uuid":"6${ui_id}82","PriceBookId":0,"InvoiceDetails":[{"Uuid":"34${ui_id}3","Quantity":${so_luong_hh},"Discount":0,"OrderDetailId":0,"ProductId":${product_id},"IsBatchExpireControl":false,"Price":${base_price},"IsMaster":true,"ProductCode":"${ma_hh_mua}"}],"BranchId":${BRANCH_ID},"CustomerId":${cust_id},"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":0,"Type":1,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":0,"PrintPromotionInfo":"${promotion_name_1}","AttachedProducts":[],"Discount":${discount_1},"RelatedCategoryIds":"","PromotionName":"${promotion_name_1}","ProductQty":0},{"PromotionInfo":"${promotion_name_2}","InvoiceValue":5,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":0,"Type":1,"DiscountRatio":${discount_ratio_2},"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":0,"PrintPromotionInfo":"${promotion_name_2}","AttachedProducts":[],"Discount":${khuyem_mai_2},"RelatedCategoryIds":"","PromotionName":"${promotion_name_2}","ProductQty":0}],"SoldById":${sold_id},"SaleChannelId":${sale_ch_id},"UsingCod":0,"Discount":${chiet_khau},"Total":${tien_hang},"PaymingAmount":${tien_hang}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn gộp hai chương trình khuyến mại VNĐ VÀ VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code_1}     ${promotion_code_2}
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
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['Discount']}
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_2}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['Discount']}
    #Tính tiền
    ${tien_hang_truoc_km}    evaluate     (${base_price}*${so_luong_hh})
#    ${khuyem_mai_2}    evaluate     (${tien_hang_truoc_km}*${discount_ratio_2})/100
    ${chiet_khau}     evaluate      ${discount_1}+${discount_2}
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${chiet_khau}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     set variable     {"Invoice":{"Discount":${chiet_khau},"InvoiceDetails":[{"ProductCode":"${ma_hh_mua}","Price":${base_price},"ProductId":${product_id},"Quantity":${so_luong_hh},"OrderDetailId":0,"IsMaster":true,"Uuid":"0${ui_id}12","IsBatchExpireControl":false,"Discount":0}],"SoldById":${sold_id},"Payments":[{"Id":-1,"Method":"Transfer","Amount":${tien_hang}}],"CustomerId":${cust_id},"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":0,"Type":1,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":0,"PrintPromotionInfo":"${promotion_name_1}","AttachedProducts":[],"Discount":${discount_1},"RelatedCategoryIds":"","PromotionName":"${promotion_name_1}","ProductQty":0},{"PromotionInfo":"${promotion_name_2}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":0,"Type":1,"DiscountRatio":0,"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":0,"PrintPromotionInfo":"${promotion_name_2}","AttachedProducts":[],"Discount":${discount_2},"RelatedCategoryIds":"","PromotionName":"${promotion_name_2}","ProductQty":0}],"BranchId":${BRANCH_ID},"UsingCod":0,"PriceBookId":0,"Uuid":"2d${ui_id}b6","FromFbPos":true,"Total":${tien_hang},"SaleChannelId":${sale_ch_id},"TotalInvoice":${tien_hang},"PaymingAmount":${tien_hang},"TotalPaymentInvoice":${tien_hang}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn với 2 CTKM giảm giá hóa đơn theo % với hh thường 2 dòng
    [Documentation]    ${so_luong_hh} Của hàng hóa 1 bằng với ${so_luong_hh} của hàng hóa 2, (2 sản phẩm mua với số lượng bằng nhau)
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua_1}    ${ma_hh_mua_2}     ${so_luong_hh}    ${promotion_code_1}    ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ui_id}    generate random string     12    [NUMBERS]
#   ### Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    get user id
    ## tt hàng hóa mua 1
    ${sp_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua_1}
    ${product_id_1}    set variable      ${sp_inf['Data'][0]['ProductId']}
    ${base_price_1}    set variable      ${sp_inf['Data'][0]['BasePrice']}
    ## tt hàng hóa mua 2
    ${sp_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua_2}
    ${product_id_2}    set variable      ${sp_inf['Data'][0]['ProductId']}
    ${base_price_2}    set variable      ${sp_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM số 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_ratio_1}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['DiscountRatio']}
    # Lấy thông tin khuyến mại trong mã KM số 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_ratio_2}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['DiscountRatio']}
    #Tính tiền
    ${tien_hang_truoc_km}    evaluate     (${base_price_1}+${base_price_2})*${so_luong_hh}
    ${tien_km_1}    evaluate    (${discount_ratio_1}*${base_price_1})/100
    ${tien_km_2}    evaluate    (${discount_ratio_2}*${base_price_2})/100
    ${tien_km}    evaluate    ${tien_km_1}+${tien_km_2}
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${tien_km}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     set variable     {"Invoice":{"TotalPaymentInvoice":${tien_hang},"TotalInvoice":${tien_hang},"PriceBookId":0,"FromFbPos":true,"InvoiceDetails":[{"IsMaster":true,"Quantity":${so_luong_hh},"Discount":0,"ProductCode":"${ma_hh_mua_1}","OrderDetailId":0,"Price":${base_price_1},"IsBatchExpireControl":false,"ProductId":${product_id_2},"Uuid":"${ui_id}b2"},{"ProductId":${product_id_1},"IsBatchExpireControl":false,"IsMaster":true,"Discount":0,"ProductCode":"${ma_hh_mua_2}","Price":${base_price_2},"Uuid":"594d6${ui_id}473ceba","Quantity":${so_luong_hh},"OrderDetailId":0}],"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}","InvoiceValue":5,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":0,"Type":1,"DiscountRatio":${discount_ratio_1},"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":0,"PrintPromotionInfo":"${promotion_name_1}","AttachedProducts":[],"Discount":${tien_km_1},"RelatedCategoryIds":"","PromotionName":"${promotion_name_1}","ProductQty":0},{"PromotionInfo":"${promotion_name_2}","InvoiceValue":7,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":0,"Type":1,"DiscountRatio":${discount_ratio_1},"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":0,"PrintPromotionInfo":"${promotion_name_2}","AttachedProducts":[],"Discount":${tien_km_2},"RelatedCategoryIds":"","PromotionName":"${promotion_name_2}","ProductQty":0}],"Payments":[{"Method":"Transfer","Id":-1,"Amount":${tien_hang}}],"SaleChannelId":${sale_ch_id},"UsingCod":0,"Discount":${tien_km},"BranchId":${BRANCH_ID},"Total":${tien_hang},"PaymingAmount":${tien_hang},"Uuid":"a${ui_id}c4","CustomerId":${cust_id},"SoldById":${sold_id}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn gộp khuyến mại hàng hóa và hóa đơn 1 dòng
    [Documentation]    ${promotion_code_1} Là mã khuyến mại hàng hóa,  ${promotion_code_2} là mã khuyến mại hóa đơn
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua_1}       ${so_luong_hh}    ${promotion_code_1}    ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ui_id}    generate random string     12    [NUMBERS]
#   ### Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    get user id
    ## tt hàng hóa mua 1
    ${sp_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua_1}
    ${product_id_1}    set variable      ${sp_inf['Data'][0]['ProductId']}
    ${base_price_1}    set variable      ${sp_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM số 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    # Lấy thông tin khuyến mại trong mã KM số 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_2}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['Discount']}
    #Tính tiền
    ${tien_hang_truoc_km}    evaluate     ${base_price_1}*${so_luong_hh}
    ${tien_km}    evaluate    ${discount_1}+${discount_2}
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${tien_km}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     set variable    {"Invoice":{"SaleChannelId":${sale_ch_id},"FromFbPos":true,"InvoiceDetails":[{"Price":${base_price_1},"OrderDetailId":0,"IsBatchExpireControl":false,"ProductId":${product_id_1},"Quantity":${so_luong_hh},"IsMaster":true,"Discount":${discount_1},"ProductCode":"${ma_hh_mua_1}","Uuid":"${ui_id}4048a1"}],"PriceBookId":0,"Discount":${discount_2},"BranchId":${BRANCH_ID},"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":${product_id_1},"TargetType":1,"RelatedProductIds":"${product_id_1}","Type":8,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${product_id_1},"GiftPointRatio":0,"PrintPromotionInfo":"${promotion_name_1}","GiftPoint":0,"AttachedProducts":[],"Discount":${discount_1},"RelatedCategoryIds":"","ProductQty":${so_luong_hh}},{"PromotionInfo":"${promotion_name_2}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":0,"Type":1,"DiscountRatio":0,"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":-1,"GiftPointRatio":0,"GiftPoint":0,"PrintPromotionInfo":"${promotion_name_2}","AttachedProducts":[],"Discount":${discount_2},"RelatedCategoryIds":"","ProductQty":0}],"CustomerId":${cust_id},"UsingCod":0,"Payments":[{"Id":-1,"Amount":${tien_hang},"Method":"Transfer"}],"PaymingAmount":${tien_hang},"Uuid":"62${ui_id}7a5","Total":${tien_hang},"SoldById":${sold_id},"TotalInvoice":${tien_hang},"TotalPaymentInvoice":${tien_hang}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile áp dụng KM hàng hóa giảm giá bán VNĐ theo số lượng mua cho hàng lodate
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code_1}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${unit_lodate}      set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_mua}
    ${hsd_hh1}    set variable     ${lodate1.json()['Data'][0]['Id']}
    # Lấy thông tin khuyến mại trong mã KM 1 (khuyến mại mua hàng giảm giá theo số lượng mua
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    #Tính tiền
    ${tien_hang}    evaluate     ${so_luong_hh}*(${gia_hh_mua}-${discount_1})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"CustomerId":${cust_id},"InvoiceDetails":[{"Price":${gia_hh_mua},"IsBatchExpireControl":true,"ProductCode":"${ma_hh_mua}","ProductBatchExpireId":${hsd_hh1},"OrderDetailId":0,"Uuid":"ebdd78${ui_id}0894","Discount":${discount_1},"Quantity":${so_luong_hh},"ProductId":${hh_mua_id},"IsMaster":true}],"SaleChannelId":${sale_ch_id},"DeliveryDetail":{"SenderMobile":"","Height":1,"WardName":"","TotalPrice":${tien_hang},"Price":0,"UsingPriceCod":1,"Type":0,"OrderService":"","ContactNumber":"02222255","Address":"","Length":1,"Width":1,"UseDefaultPartner":false,"SenderAddress":"1","Weight":500,"Status":1,"Receiver":"Nguyễn Sinh","SenderWardId":0,"Products":"[{\\"name\\":\\"${ten_hh_mua}-(${unit_lodate})\\",\\"quantity\\":${so_luong_hh}}]","SenderLocationId":0},"TotalPaymentInvoice":${tien_hang},"Discount":0,"PriceBookId":0,"PaymingAmount":${tien_hang},"Uuid":"da2bf${ui_id}fbf","TotalInvoice":${tien_hang},"Total":${tien_hang},"Payments":[{"Amount":${tien_hang},"Id":-1,"Method":"Transfer"}],"SoldById":${sold_id},"BranchId":${BRANCH_ID},"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":8,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_1}","AttachedProducts":[],"Discount":${discount_1},"RelatedCategoryIds":"","ProductQty":1}],"UsingCod":1,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile áp dụng KM mua hàng lodate được giảm giá % theo số lượng mua
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code_1}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${unit_lodate}      set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_mua}
    ${hsd_hh1}    set variable     ${lodate1.json()['Data'][0]['Id']}
    # Lấy thông tin khuyến mại trong mã KM 1 (khuyến mại mua hàng giảm giá theo số lượng mua
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_ratio}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscountRatio']}
    #Tính tiền
    ${tien_km}    evaluate    (${discount_ratio}*${gia_hh_mua})/100
    ${tien_hang}    evaluate     ${so_luong_hh}*(${gia_hh_mua}-${tien_km})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"SaleChannelId":${sale_ch_id},"PaymingAmount":${tien_hang},"UsingCod":1,"Discount":0,"SoldById":${sold_id},"PriceBookId":0,"DeliveryDetail":{"OrderService":"","Height":1,"Address":"","SenderMobile":"","Price":0,"Length":1,"UsingPriceCod":1,"SenderWardId":0,"UseDefaultPartner":false,"WardName":"","SenderLocationId":0,"Status":1,"TotalPrice":${tien_hang},"Weight":500,"Width":1,"Products":"[{\\"name\\":\\"${ten_hh_mua}-(${unit_lodate})\\",\\"quantity\\":${so_luong_hh}}]","Type":0,"Receiver":"","SenderAddress":"1"},"TotalInvoice":${tien_hang},"TotalPaymentInvoice":${tien_hang},"Payments":[{"Method":"Transfer","Amount":${tien_hang},"Id":-1}],"BranchId":${BRANCH_ID},"Total":${tien_hang},"FromFbPos":true,"CustomerId":${cust_id},"InvoiceDetails":[{"Discount":${tien_km},"Uuid":"0fa${ui_id}024","Quantity":${so_luong_hh},"IsBatchExpireControl":true,"ProductCode":"${ma_hh_mua}","IsMaster":true,"ProductBatchExpireId":${hsd_hh1},"OrderDetailId":0,"Price":${gia_hh_mua},"ProductId":${hh_mua_id}}],"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_ratio}%","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":8,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_ratio}%","AttachedProducts":[],"Discount":${tien_km},"RelatedCategoryIds":"","ProductQty":1}],"Uuid":"0e${ui_id}ff48a6"}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile áp dụng KM hàng hóa giảm giá bán VNĐ theo số lượng mua cho hàng thường
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1 (khuyến mại mua hàng giảm giá theo số lượng mua
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    #Tính tiền
    ${tien_hang}    evaluate     ${so_luong_hh}*(${gia_hh_mua}-${discount})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"InvoiceDetails":[{"Quantity":${so_luong_hh},"IsBatchExpireControl":false,"ProductCode":"${ma_hh_mua}","Uuid":"0ea${ui_id}8c193","OrderDetailId":0,"IsMaster":true,"Price":${gia_hh_mua},"ProductId":${hh_mua_id},"Discount":${discount}}],"InvoicePromotions":[{"PromotionInfo":"${promotion_name}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":8,"DiscountRatio":0,"PromotionId":${promotion_id},"SalePromotionId":${sale_id},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount}","AttachedProducts":[],"Discount":${discount},"RelatedCategoryIds":"","ProductQty":2}],"Uuid":"6${ui_id}6e2","CustomerId":${cust_id},"Discount":0,"SaleChannelId":${sale_ch_id},"Payments":[{"Method":"Transfer","Id":-1,"Amount":${tien_hang}}],"DeliveryDetail":{"Length":1,"SenderLocationId":0,"Products":"[{\"name\":\"${ten_hh_mua}\",\"quantity\":${so_luong_hh}}]","Status":1,"UsingPriceCod":1,"Receiver":"${cust_name}","Address":"","Weight":500,"SenderMobile":"","SenderAddress":"1","TotalPrice":${tien_hang},"Width":1,"UseDefaultPartner":false,"SenderWardId":0,"Height":1,"OrderService":"","WardName":"","Price":0,"Type":0},"SoldById":${sold_id},"TotalPaymentInvoice":${tien_hang},"UsingCod":1,"BranchId":${BRANCH_ID},"PriceBookId":0,"Total":${tien_hang},"FromFbPos":true,"PaymingAmount":${tien_hang},"TotalInvoice":${tien_hang}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile áp dụng hai KM hàng hóa mua hàng giảm giá hàng theo VNĐ
    [Documentation]    Testcase: mua 6 hàng hóa A, chọn ct KM 1 giảm giá 2000 đồng cho HH1, và chọn CTKM2 giảm giá 10000 cho hh 2
    ...    ${promotion_code_1} = mã Km mua hàng giảm giá hàng 1, ${promotion_code_2}= mã Km mua hàng giảm giá hàng 2
    ...     ex: ${promotion_code_1} = mã Km giảm giá mua 5 hh A, giảm giá 20000 cho hàng B,     ${promotion_code_2} = mã Km giảm giá mua 3 giảm giá 2000 giảm giá 20000 cho hàng C
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### hàng KM 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_1}
    ${ten_hh_km_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_1_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### HÀNG km 2
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_2}
    ${ten_hh_km_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_2_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    ###
    # Lấy thông tin khuyến mại trong mã KM 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    #Tính tiền
    ${tien_hh1}     evaluate    (${gia_hh_km_1}-${discount_1})*${so_luong_km_1}
    ${tien_hh2}     evaluate    (${gia_hh_km_2}-${discount_2})*${so_luong_km_2}
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})+${tien_hh1}+${tien_hh2}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"DeliveryDetail":{"UsingPriceCod":1,"Price":0,"Receiver":"${cust_name}","Length":1,"Width":1,"Address":"","SenderLocationId":0,"SenderWardId":0,"SenderMobile":"","Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_km_1}\\",\\"quantity\\":1},{\\"name\\":\\"${ten_hh_km_2}\\",\\"quantity\\":1}]","Type":0,"SenderAddress":"1","Weight":500,"UseDefaultPartner":false,"TotalPrice":${tien_hang},"OrderService":"","WardName":"","Status":1,"Height":1},"TotalPaymentInvoice":${tien_hang},"Discount":0,"FromFbPos":true,"BranchId":${BRANCH_ID},"PriceBookId":0,"CustomerId":${cust_id},"PaymingAmount":${tien_hang},"Total":${tien_hang},"TotalInvoice":${tien_hang},"SaleChannelId":${sale_ch_id},"SoldById":${sold_id},"Uuid":"a6a${ui_id}b69","UsingCod":1,"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_1} cho ${so_luong_km_1} ${ten_hh_km_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":5,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_1} cho ${so_luong_km_1} ${ten_hh_km_1}","AttachedProducts":[],"Discount":${discount_1},"RelatedCategoryIds":"","ProductQty":${so_luong_hh}},{"PromotionInfo":"${promotion_name_2}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_2} cho ${so_luong_km_2} ${ten_hh_km_2}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":5,"DiscountRatio":0,"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_2} cho ${so_luong_km_2} ${ten_hh_km_2}","AttachedProducts":[],"Discount":${discount_2},"RelatedCategoryIds":"","ProductQty":${so_luong_hh}}],"InvoiceDetails":[{"Price":${gia_hh_mua},"IsBatchExpireControl":false,"OrderDetailId":0,"IsMaster":true,"Quantity":${so_luong_hh},"ProductCode":"${ma_hh_mua}","Uuid":"41a9${ui_id}858b","ProductId":${hh_mua_id},"Discount":0},{"Price":${gia_hh_km_1},"SalePromotionId":${sale_id_1},"Uuid":"03${ui_id}be99","ProductCode":"${ma_hh_km_1}","Quantity":${so_luong_km_1},"ProductId":${hh_km_1_id},"OrderDetailId":0,"IsBatchExpireControl":false,"IsMaster":true,"Discount":${discount_1}},{"Quantity":${so_luong_km_2},"SalePromotionId":${sale_id_2},"IsMaster":true,"Price":${gia_hh_km_2},"Uuid":"20d${ui_id}6","OrderDetailId":0,"ProductId":${hh_km_2_id},"ProductCode":"${ma_hh_km_2}","IsBatchExpireControl":false,"Discount":${discount_2}}],"Payments":[{"Id":-1,"Amount":${tien_hang},"Method":"Transfer"}]}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile áp dụng hai KM hàng hóa mua hàng giảm giá hàng theo VNĐ + %
    [Documentation]    Testcase: mua 6 hàng hóa A, chọn ct KM 1 giảm giá 2000 đồng cho HH1, và chọn CTKM2 giảm giá 9% cho hh 2
    ...    ${promotion_code_1} = mã Km mua hàng giảm giá hàng 1 theo VNĐ , ${promotion_code_2}= mã Km mua hàng giảm giá hàng 2 THEO %
    ...     ex: ${promotion_code_1} = mã Km giảm giá mua 5 hh A, giảm giá 20000 cho hàng B,     ${promotion_code_2} = mã Km giảm giá mua 3 giảm giá 9% cho hàng C
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### hàng KM 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_1}
    ${ten_hh_km_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_1_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### HÀNG km 2
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_2}
    ${ten_hh_km_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_2_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    ###
    # Lấy thông tin khuyến mại trong mã KM 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_ratio}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscountRatio']}
    ${discount_2}    evaluate    (${discount_ratio}*${gia_hh_km_2})/100
    #Tính tiền
    ${gg_hh}        evaluate     (${discount_ratio}*${gia_hh_mua})/100
    ${tien_hh1}     evaluate    (${gia_hh_km_1}-${discount_1})*${so_luong_km_1}
    ${tien_hh2}     evaluate    (${gia_hh_km_2}-${discount_2})*${so_luong_km_2}
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})+${tien_hh1}+${tien_hh2}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"SaleChannelId":${sale_ch_id},"SoldById":${sold_id},"UsingCod":1,"Total":${tien_hang},"PriceBookId":0,"Uuid":"992${ui_id}6d8","CustomerId":${cust_id},"Discount":0,"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_1} cho ${so_luong_km_1} ${ten_hh_km_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":5,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh}${ten_hh_mua} giảm giá ${discount_1} cho ${so_luong_km_1} ${ten_hh_km_1}","AttachedProducts":[],"Discount":${discount_1},"RelatedCategoryIds":"","ProductQty":${so_luong_hh}},{"PromotionInfo":"${promotion_name_2}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_ratio}% cho ${so_luong_km_2} ${ten_hh_km_2}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":5,"DiscountRatio":0,"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_ratio}% cho ${so_luong_km_2} ${ten_hh_km_2}","AttachedProducts":[],"Discount":${gg_hh},"RelatedCategoryIds":"","ProductQty":${so_luong_hh}}],"TotalInvoice":${tien_hang},"FromFbPos":true,"PaymingAmount":${tien_hang},"DeliveryDetail":{"Type":0,"OrderService":"","SenderMobile":"","UseDefaultPartner":false,"Weight":500,"Width":1,"Price":0,"Address":"","SenderWardId":0,"UsingPriceCod":1,"WardName":"","Status":1,"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_km_1}\\",\\"quantity\\":1},{\\"name\\":\\"${ten_hh_km_2}\\",\\"quantity\\":1}]","Height":1,"Receiver":"${cust_name}","Length":1,"SenderLocationId":0,"TotalPrice":${tien_hang},"SenderAddress":"1"},"BranchId":${BRANCH_ID},"Payments":[{"Amount":${tien_hang},"Id":-1,"Method":"Transfer"}],"InvoiceDetails":[{"Quantity":${so_luong_hh},"ProductCode":"${ma_hh_mua}","OrderDetailId":0,"Uuid":"dfc${ui_id}a70c2","IsMaster":true,"Price":${gia_hh_mua},"IsBatchExpireControl":false,"ProductId":${hh_mua_id},"Discount":0},{"OrderDetailId":0,"Quantity":${so_luong_km_1},"ProductCode":"${ma_hh_km_1}","ProductId":${hh_km_1_id},"Uuid":"f2f${ui_id}2f","SalePromotionId":${promotion_id_1},"Price":${gia_hh_km_1},"IsMaster":true,"Discount":${discount_1},"IsBatchExpireControl":false},{"SalePromotionId":${promotion_id_2},"ProductCode":"${ma_hh_km_2}","Uuid":"f775${ui_id}30","OrderDetailId":0,"IsBatchExpireControl":false,"Discount":${discount_2},"ProductId":${hh_km_2_id},"Price":${gia_hh_km_2},"Quantity":${so_luong_km_2},"IsMaster":true}],"TotalPaymentInvoice":${tien_hang}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile áp dụng KM hàng hóa mua hàng giảm giá hàng theo %
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km}     ${so_luong_km}  ${promotion_code}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### hàng KM 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km}
    ${ten_hh_km}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ###
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_ratio}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscountRatio']}
    ${discount_2}    evaluate    (${discount_ratio}*${gia_hh_km})/100
    #Tính tiền
    ${tien_hh}     evaluate    (${gia_hh_km}-${discount_2})*${so_luong_km}
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})+${tien_hh}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"SaleChannelId":${sale_ch_id},"SoldById":${sold_id},"TotalInvoice":${tien_hang},"InvoiceDetails":[{"IsBatchExpireControl":false,"ProductId":${hh_mua_id},"ProductCode":"${ma_hh_mua}","IsMaster":true,"Uuid":"8f2${ui_id}6d","Price":${gia_hh_mua},"Discount":0,"OrderDetailId":0,"Quantity":${so_luong_hh}},{"ProductCode":"${ma_hh_km}","Price":${gia_hh_km},"Discount":${discount_2},"IsBatchExpireControl":false,"OrderDetailId":0,"SalePromotionId":${promotion_id},"IsMaster":true,"Quantity":${so_luong_km},"Uuid":"7a${ui_id}5c15","ProductId":${hh_km_id}}],"InvoicePromotions":[{"PromotionInfo":"${promotion_name}: ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_ratio}% cho ${so_luong_km} ${ten_hh_km}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":5,"DiscountRatio":0,"PromotionId":${promotion_id},"SalePromotionId":${sale_id},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_ratio}% cho ${so_luong_km} ${ten_hh_km}","AttachedProducts":[],"Discount":${discount_2},"RelatedCategoryIds":"","ProductQty":${so_luong_hh}}],"FromFbPos":true,"Total":${tien_hang},"Uuid":"d9c${ui_id}894","UsingCod":1,"PaymingAmount":${tien_hang},"Discount":0,"Payments":[{"Id":-1,"Amount":${tien_hang},"Method":"Transfer"}],"DeliveryDetail":{"Weight":500,"SenderMobile":"","Receiver":"${cust_name}","Type":0,"SenderLocationId":0,"Status":1,"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_km}\\",\\"quantity\\":${so_luong_km}}]","Address":"","UsingPriceCod":1,"TotalPrice":${tien_hang},"Price":0,"Length":1,"Width":1,"WardName":"","SenderAddress":"1","SenderWardId":0,"UseDefaultPartner":false,"Height":1,"OrderService":""},"CustomerId":${cust_id},"TotalPaymentInvoice":${tien_hang},"PriceBookId":0,"BranchId":${BRANCH_ID}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn lodate trên mobile với nhiều lô
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_lo_1}     ${so_luong_lo_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    # tt người dùng
#    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    get user id
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${fullname}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${price}          set variable    ${sp1_inf['Data'][0]['BasePrice']}
    ${product_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${product_code}      set variable     ${sp1_inf['Data'][0]['Code']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_mua}
    ${hsd_lo_1}    set variable     ${lodate1.json()['Data'][0]['Id']}
    ${hsd_lo_2}    set variable     ${lodate1.json()['Data'][1]['Id']}
    ${amount}   evaluate     ${price}*${so_luong_lo_1}+${price}*${so_luong_lo_2}
    ${so_luong}    evaluate    ${so_luong_lo_1}+${so_luong_lo_2}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    ${body}    catenate    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${cust_id} , "Discount": 0, "FromFbPos": true, "InvoiceDetails": [ { "Discount": 0, "IsBatchExpireControl": true, "IsMaster": true, "OrderDetailId": 0, "Price": ${price}, "ProductBatchExpireId": ${hsd_lo_1}, "ProductCode": "${product_code}", "ProductId": ${product_id}, "Quantity": ${so_luong_lo_1}, "Uuid": "" }, { "Discount": 0, "IsBatchExpireControl": true, "IsMaster": true, "OrderDetailId": 0, "Price": ${price}, "ProductBatchExpireId": ${hsd_lo_2}, "ProductCode": "${product_code}", "ProductId": ${product_id}, "Quantity": ${so_luong_lo_2}, "Uuid": "" } ], "InvoicePromotions": [], "Payments": [ { "Amount": ${amount}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${amount}, "PriceBookId": 0, "SaleChannelId": ${sale_ch_id}, "SoldById": ${sold_id}, "Total": ${amount}, "TotalInvoice": ${amount}, "TotalPaymentInvoice": ${amount}, "UsingCod": 0, "Uuid": "" } }
    log    ${body}
    Create Session    API     ${API_URL_MOBILE}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    /invoices?v=1&widgetVersion=v3     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo hóa đơn mobile áp dụng KM hóa đơn giảm giá hàng hóa khi tổng tiền hàng thỏa mãn điều kiện
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km}     ${so_luong_km}     ${promotion_code}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### hàng KM 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km}
    ${ten_hh_km}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ###
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${InvoiceValue}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['InvoiceValue']}
    ${InvoiceValue}     Convert To Integer      ${InvoiceValue}
    ${discount_ratio}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscountRatio']}
    ${discount_2}    evaluate    (${discount_ratio}*${gia_hh_km})/100
    #Tính tiền
    ${tien_hh}     evaluate    (${gia_hh_km}-${discount_2})*${so_luong_km}
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})+${tien_hh}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"InvoicePromotions":[{"PromotionInfo":"${promotion_name}: Tổng tiền hàng từ ${InvoiceValue} giảm ${discount_ratio}% cho ${ten_hh_km} được áp dụng KM trên hoá đơn","SalePromotionId":${sale_id},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ ${InvoiceValue} giảm ${discount_ratio}% cho ${ten_hh_km} được áp dụng KM trên hoá đơn","InvoiceId":0,"Type":3,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":${so_luong_km},"TargetProductId":0,"TargetType":0,"Discount":0}],"CustomerId":${cust_id},"Discount":0,"SoldById":${sold_id},"SaleChannelId":${sale_ch_id},"Uuid":"c8${ui_id}9","UsingCod":1,"BranchId":${BRANCH_ID},"PaymingAmount":${tien_hang},"Total":${tien_hang},"FromFbPos":true,"PriceBookId":0,"TotalInvoice":${tien_hang},"Payments":[{"Method":"Transfer","Id":-1,"Amount":${tien_hang}}],"DeliveryDetail":{"UseDefaultPartner":false,"Weight":500,"Length":1,"Address":"","Receiver":"McVPb","SenderLocationId":0,"SenderMobile":"0374656378","Status":1,"Height":1,"TotalPrice":${tien_hang},"UsingPriceCod":1,"SenderWardId":0,"Width":1,"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_km}\\",\\"quantity\\":${so_luong_km}}]","SenderAddress":"1","Type":0,"Price":0,"OrderService":""},"InvoiceDetails":[{"Price":${gia_hh_mua},"OrderDetailId":0,"IsBatchExpireControl":false,"Uuid":"c9${ui_id}a7f","Discount":0,"ProductCode":"${ma_hh_mua}","Quantity":${so_luong_hh},"IsMaster":true,"ProductId":${hh_mua_id}},{"ProductCode":"${ma_hh_km}","ProductId":${hh_km_id},"Uuid":"4d${ui_id}38f1","IsBatchExpireControl":false,"IsMaster":true,"Discount":${discount_2},"Price":${gia_hh_km},"OrderDetailId":0,"SalePromotionId":${promotion_id},"Quantity":${so_luong_km}}],"TotalPaymentInvoice":${tien_hang}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile áp dụng hai KM hóa đơn giảm giá hàng theo VNĐ + % khi tổng tiền thỏa mãn điều kiện
    [Documentation]    Testcase: mua hàng hóa đủ 200k, chọn ct KM 1 giảm giá 2000 đồng cho HH1, và chọn CTKM2 giảm giá 9% cho hh 2
    ...    ${promotion_code_1} = mã Km mua hàng giảm giá hàng 1 theo VNĐ , ${promotion_code_2}= mã Km mua hàng giảm giá hàng 2 THEO %
    ...     ex: ${promotion_code_1} = mã Km giảm giá mua 5 hh A, giảm giá 20000 cho hàng B,     ${promotion_code_2} = mã Km giảm giá mua 3 giảm giá 9% cho hàng C
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### hàng KM 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_1}
    ${ten_hh_km_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_1_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### HÀNG km 2
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_2}
    ${ten_hh_km_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_2_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    ${invoice_value}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['InvoiceValue']}
    ${invoice_value_1}     Convert To Integer      ${invoice_value}
    ###
    # Lấy thông tin khuyến mại trong mã KM 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${invoice_value}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['InvoiceValue']}
    ${invoice_value_2}     Convert To Integer      ${invoice_value}
    ${discount_ratio}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscountRatio']}
    ${discount_2}    evaluate    (${discount_ratio}*${gia_hh_km_2})/100
    #Tính tiền
    ${gg_hh}        evaluate     (${discount_ratio}*${gia_hh_mua})/100
    ${tien_hh1}     evaluate    (${gia_hh_km_1}-${discount_1})*${so_luong_km_1}
    ${tien_hh2}     evaluate    (${gia_hh_km_2}-${discount_2})*${so_luong_km_2}
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})+${tien_hh1}+${tien_hh2}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"BranchId":${BRANCH_ID},"Payments":[{"Id":-1,"Amount":${tien_hang},"Method":"Transfer"}],"FromFbPos":true,"Total":${tien_hang},"TotalInvoice":${tien_hang},"Discount":0,"SoldById":${sold_id},"SaleChannelId":${sale_ch_id},"DeliveryDetail":{"SenderMobile":"","Address":"","Status":1,"UsingPriceCod":1,"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_km_2}\\",\\"quantity\\":${so_luong_km_2}},{\\"name\\":\\"${ten_hh_km_1}\\",\\"quantity\\":${so_luong_km_1}}]","Type":0,"Receiver":"${cust_name}","Length":1,"SenderWardId":0,"TotalPrice":${tien_hang},"SenderAddress":"1","Price":0,"Weight":500,"OrderService":"","Height":1,"Width":1,"UseDefaultPartner":false,"SenderLocationId":0},"PaymingAmount":${tien_hang},"TotalPaymentInvoice":${tien_hang},"InvoiceDetails":[{"Price":${gia_hh_mua},"ProductId":${hh_mua_id},"Uuid":"a4${ui_id}9d","IsBatchExpireControl":false,"ProductCode":"${ma_hh_mua}","Quantity":${so_luong_hh},"OrderDetailId":0,"Discount":0,"IsMaster":true},{"ProductCode":"${ma_hh_km_2}","Discount":${discount_2},"Price":${gia_hh_km_2},"SalePromotionId":${promotion_id_2},"IsMaster":true,"IsBatchExpireControl":false,"Uuid":"45${ui_id}d4","Quantity":1,"OrderDetailId":0,"ProductId":${hh_km_2_id}},{"IsBatchExpireControl":false,"Price":${gia_hh_km_1},"OrderDetailId":0,"SalePromotionId":${promotion_id_1},"ProductId":${hh_km_1_id},"Uuid":"17f${ui_id}04c","ProductCode":"${ma_hh_km_1}","Discount":${discount_1},"Quantity":${so_luong_km_1},"IsMaster":true}],"CustomerId":${cust_id},"Uuid":"cb${ui_id}c5","PriceBookId":0,"InvoicePromotions":[{"PromotionInfo":"${promotion_name_2}: Tổng tiền hàng từ ${invoice_value_2} giảm ${discount_ratio}% cho ${so_luong_km_2} ${ten_hh_km_2} được áp dụng KM trên hoá đơn","SalePromotionId":${sale_id_2},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_2},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ ${invoice_value_2} giảm ${discount_ratio}% cho ${so_luong_km_2} ${ten_hh_km_2} được áp dụng KM trên hoá đơn","InvoiceId":0,"Type":3,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":${so_luong_km_2},"TargetProductId":0,"TargetType":0,"Discount":0},{"PromotionInfo":"${promotion_name_1}: Tổng tiền hàng từ ${invoice_value_1} giảm ${discount_1} cho ${so_luong_km_2} ${ten_hh_km_1} được áp dụng KM trên hoá đơn","SalePromotionId":${sale_id_1},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_1},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ ${invoice_value_1} giảm ${discount_1} cho ${so_luong_km_2} ${ten_hh_km_1} được áp dụng KM trên hoá đơn","InvoiceId":0,"Type":3,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":1,"TargetProductId":0,"TargetType":0,"Discount":0}],"UsingCod":1}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile áp dụng KM hàng hóa giảm giá theo số lượng mua + KM hóa đơn giảm giá hàng theo VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km}     ${so_luong_km}     ${promotion_code_1}    ${promotion_code_2}
    [Documentation]    Testcase: mua 3 hàng hóa A + áp dụng KM giảm giá 2000đ cho hh A
    ...    Tổng tiền hàng của hóa đơn khi mua 3 hh A > 230000đ Aps dụng KM 2 -> giảm giá 4000đ cho hàng hóa B
    ...    ${promotion_code_1} = mã Km hàng hóa mua 3 giảm giá 2000 , ${promotion_code_2}= mã Km mua hàng giảm giá hàng 2 THEO vnđ
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua - giảm giá hàng hóa
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### hàng KM 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km}
    ${ten_hh_km_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_1_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    ###
    # Lấy thông tin khuyến mại trong mã KM 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${invoice_value}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['InvoiceValue']}
    ${invoice_value_2}     Convert To Integer      ${invoice_value}
    ${discount_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    #Tính tiền
    ${tien_hh_km}     evaluate    (${gia_hh_km_1}-${discount_2})*${so_luong_km}
    ${tien_hh_mua}     evaluate    (${gia_hh_mua}-${discount_1})*${so_luong_hh}
    ${tien_hang}    evaluate     ${tien_hh_mua}+${tien_hh_km}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"Total":${tien_hang},"CustomerId":${cust_id},"TotalPaymentInvoice":${tien_hang},"BranchId":${BRANCH_ID},"Discount":0,"Uuid":"256c${ui_id}4b1","PriceBookId":0,"TotalInvoice":${tien_hang},"UsingCod":1,"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":8,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_1}","AttachedProducts":[],"Discount":${discount_1},"RelatedCategoryIds":"","ProductQty":1},{"PromotionInfo":"${promotion_name_2}: Tổng tiền hàng từ ${invoice_value_2} giảm ${discount_2} cho ${so_luong_km} ${ten_hh_km_1} được áp dụng KM trên hoá đơn","SalePromotionId":${sale_id_2},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_2},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ ${invoice_value_2} giảm ${discount_2} cho ${so_luong_km} ${ten_hh_km_1} được áp dụng KM trên hoá đơn","InvoiceId":0,"Type":3,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":1,"TargetProductId":0,"TargetType":0,"Discount":0}],"SoldById":${sold_id},"SaleChannelId":${sale_ch_id},"FromFbPos":true,"DeliveryDetail":{"Type":0,"Price":0,"Height":1,"Length":1,"Status":1,"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_km_1}\\",\\"quantity\\":${so_luong_km}}]","Weight":500,"OrderService":"","SenderMobile":"","SenderAddress":"1","Receiver":"${cust_name}","Width":1,"SenderLocationId":0,"SenderWardId":0,"Address":"","UsingPriceCod":1,"UseDefaultPartner":false,"TotalPrice":${tien_hang}},"InvoiceDetails":[{"Uuid":"ff${ui_id}4ea","OrderDetailId":0,"Discount":${discount_1},"ProductCode":"${ma_hh_mua}","IsBatchExpireControl":false,"IsMaster":true,"Price":${gia_hh_mua},"Quantity":${so_luong_hh},"ProductId":${hh_mua_id}},{"Price":${gia_hh_km_1},"OrderDetailId":0,"Quantity":${so_luong_km},"IsMaster":true,"SalePromotionId":${promotion_id_2},"ProductCode":"${ma_hh_km}","Uuid":"4fb0${ui_id}f8c8","IsBatchExpireControl":false,"Discount":${discount_2},"ProductId":${hh_km_1_id}}],"Payments":[{"Id":-1,"Amount":${tien_hang},"Method":"Transfer"}],"PaymingAmount":${tien_hang}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile áp dụng KM hàng hóa mua hàng tặng hàng + KM hóa đơn giảm giá hàng
    [Documentation]    EX: mua 4 hàng hóa A được tặng 1 HH B và giảm giá 4000 khi mua hàng hóa C
    ...    Tổng tiền hàng của hóa đơn khi mua 4 hh A > 230000đ áp dụng KM 2 -> giảm giá 4000đ cho hàng hóa C
    ...    ${promotion_code_1} = mã Km hàng hóa mua hàng tặng hàng , ${promotion_code_2}= mã Km hóa đơn - giảm giá hàng
    [Arguments]      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### hàng KM 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_1}
    ${ten_hh_km_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_1_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### HÀNG km 2
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_2}
    ${ten_hh_km_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_2_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ###
    # Lấy thông tin khuyến mại trong mã KM 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${invoice_value}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['InvoiceValue']}
    ${invoice_value_2}     Convert To Integer      ${invoice_value}
    ${discount_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    #Tính tiền
    ${tien_hh2}     evaluate    (${gia_hh_km_2}-${discount_2})*${so_luong_km_2}
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})+${tien_hh2}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"FromFbPos":true,"PriceBookId":0,"UsingCod":1,"Discount":0,"DeliveryDetail":{"Height":1,"SenderWardId":0,"Length":1,"TotalPrice":${tien_hang},"OrderService":"","SenderMobile":"","Receiver":"${cust_name}","SenderAddress":"1","UsingPriceCod":1,"Type":0,"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_km_1}\\",\\"quantity\\":${so_luong_km_1}},{\\"name\\":\\"${ten_hh_km_2}\\",\\"quantity\\":${so_luong_km_2}}]","Width":1,"Weight":500,"Address":"","Price":0,"UseDefaultPartner":false,"Status":1,"SenderLocationId":0},"Total":${tien_hang},"TotalInvoice":${tien_hang},"SoldById":${sold_id},"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} tặng ${so_luong_km_1} ${ten_hh_km_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":6,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} tặng ${so_luong_km_1} ${ten_hh_km_1}","AttachedProducts":[],"Discount":0,"RelatedCategoryIds":"","ProductQty":${so_luong_hh}},{"PromotionInfo":"CTKM-19588 giảm giá hàng vnđ: Tổng tiền hàng từ ${invoice_value_2} giảm ${discount_2} cho ${so_luong_km_2} ${ten_hh_km_2} được áp dụng KM trên hoá đơn","SalePromotionId":${sale_id_2},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_2},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ ${invoice_value_2} giảm ${discount_2} cho ${so_luong_km_2} ${ten_hh_km_2} được áp dụng KM trên hoá đơn","InvoiceId":0,"Type":3,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":${so_luong_km_2},"TargetProductId":0,"TargetType":0,"Discount":0}],"SaleChannelId":${sale_ch_id},"PaymingAmount":${tien_hang},"Payments":[{"Amount":${tien_hang},"Method":"Transfer","Id":-1}],"InvoiceDetails":[{"ProductId":${hh_mua_id},"Price":${gia_hh_mua},"Discount":0,"IsMaster":true,"IsBatchExpireControl":false,"Uuid":"bd8${ui_id}ecde","Quantity":${so_luong_hh},"ProductCode":"${ma_hh_mua}","OrderDetailId":0},{"SalePromotionId":${promotion_id_1},"Quantity":1,"ProductId":${hh_km_1_id},"Discount":${gia_hh_km_1},"Price":${gia_hh_km_1},"Uuid":"65${ui_id}9ab","IsBatchExpireControl":false,"IsMaster":true,"ProductCode":"${ma_hh_km_1}","OrderDetailId":0},{"IsBatchExpireControl":false,"Discount":${discount_2},"Price":${gia_hh_km_2},"Quantity":1,"SalePromotionId":${promotion_id_2},"OrderDetailId":0,"IsMaster":true,"ProductId":${hh_km_2_id},"ProductCode":"${ma_hh_km_2}","Uuid":"77e${ui_id}e"}],"BranchId":${BRANCH_ID},"CustomerId":${cust_id},"Uuid":"ef${ui_id}8b5","TotalPaymentInvoice":${tien_hang}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile gộp KM hóa đơn giảm giá hóa đơn + KM hóa đơn giảm giá hàng theo VNĐ
    [Documentation]    example: Tạo hóa đơn với hàng hóa A (tổng tiền hàng > 230k) giảm giá hóa đơn 5000     ${promotion_code_1}= mã KM hóa đơn - giảm giá hóa đơn
    ...    chọn KM hóa đơn (giảm giá hàng) hàng hóa để chọn mua hàng giảm hàng với hh B (giảm giá 4000) -> Hoàn thành đơn    ${promotion_code_2}= KM hóa đơn giảm giá hàng
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km}     ${so_luong_km}     ${promotion_code_1}    ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### hàng KM 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km}
    ${ten_hh_km}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ###    mã KM hóa đơn - giảm giá hóa đơn
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${invoice_value}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['InvoiceValue']}
    ${invoice_value_1}     Convert To Integer      ${invoice_value}
    ${discount_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Discount']}
    ###
    # Lấy thông tin khuyến mại trong mã KM 2   =  KM hóa đơn giảm giá hàng
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${invoice_value}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['InvoiceValue']}
    ${invoice_value_2}     Convert To Integer      ${invoice_value}
    ${discount_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    #Tính tiền
    ${tien_hh}     evaluate    (${gia_hh_km}-${discount_2})*${so_luong_km}
    ${tien_hang_truoc_km}    evaluate     (${so_luong_hh}*${gia_hh_mua})+${tien_hh}
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${discount_1}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"SoldById":${sold_id},"InvoiceDetails":[{"IsMaster":true,"IsBatchExpireControl":false,"Discount":0,"Uuid":"42${ui_id}00","Price":${gia_hh_mua},"OrderDetailId":0,"Quantity":${so_luong_hh},"ProductId":${hh_mua_id},"ProductCode":"${ma_hh_mua}"},{"ProductId":${hh_km_id},"IsBatchExpireControl":false,"IsMaster":true,"Uuid":"f4a${ui_id}cb","ProductCode":"${ma_hh_km}","Price":${gia_hh_km},"Discount":${discount_2},"Quantity":${so_luong_km},"SalePromotionId":${promotion_id_2},"OrderDetailId":0}],"FromFbPos":true,"TotalInvoice":${tien_hang},"BranchId":${BRANCH_ID},"Total":${tien_hang},"PriceBookId":0,"Uuid":"be9${ui_id}38","CustomerId":${cust_id},"TotalPaymentInvoice":${tien_hang},"SaleChannelId":${sale_ch_id},"UsingCod":1,"Payments":[{"Amount":${tien_hang},"Method":"Transfer","Id":-1}],"PaymingAmount":${tien_hang},"Discount":${discount_1},"DeliveryDetail":{"Type":0,"SenderLocationId":0,"UseDefaultPartner":false,"SenderAddress":"1","Height":1,"Weight":500,"Address":"","Width":1,"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_km}\\",\\"quantity\\":${so_luong_km}}]","UsingPriceCod":1,"SenderMobile":"","Receiver":"${cust_name}","Status":1,"Length":1,"Price":0,"TotalPrice":${tien_hang_truoc_km},"OrderService":"","SenderWardId":0},"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Tổng tiền hàng từ ${invoice_value_1} giảm ${discount_1} cho hoá đơn","SalePromotionId":${sale_id_1},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_1},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ ${invoice_value_1} giảm ${discount_1} cho hoá đơn","InvoiceId":0,"Type":1,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":0,"TargetProductId":0,"TargetType":0,"Discount":${discount_1}},{"PromotionInfo":"${promotion_name_2}: Tổng tiền hàng từ ${invoice_value_2} giảm ${discount_2} cho ${so_luong_km} ${ten_hh_km} được áp dụng KM trên hoá đơn","SalePromotionId":${sale_id_2},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_2},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ ${invoice_value_2} giảm ${discount_2} cho ${so_luong_km} ${ten_hh_km} được áp dụng KM trên hoá đơn","InvoiceId":0,"Type":3,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":${so_luong_km},"TargetProductId":0,"TargetType":0,"Discount":0}]}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile gộp KM hóa đơn tặng hàng + KM hóa đơn giảm giá hàng
    [Documentation]    example: Tạo hóa đơn với hàng hóa A (tổng tiền hàng > 230k)  tặng 1 hh B giá 15k và giảm giá hàng hóa C 4000
    ...       ${ma_hh_km_1} - hàng hóa tặng,      ${ma_hh_km_2} - hàng hóa giảm giá
    ...       ${promotion_code_1}= mã KM hóa đơn - Tặng hàng      ${promotion_code_2}= KM hóa đơn giảm giá hàng
    [Arguments]      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### hàng KM 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_1}
    ${ten_hh_km_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_1_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### HÀNG km 2
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_2}
    ${ten_hh_km_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_2_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${invoice_value}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['InvoiceValue']}
    ${invoice_value_1}     Convert To Integer      ${invoice_value}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ###
    # Lấy thông tin khuyến mại trong mã KM 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${invoice_value}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['InvoiceValue']}
    ${invoice_value_2}     Convert To Integer      ${invoice_value}
    ${discount_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    #Tính tiền
    ${tien_hh2}     evaluate    (${gia_hh_km_2}-${discount_2})*${so_luong_km_2}
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})+${tien_hh2}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"Uuid":"04c${ui_id}49","InvoiceDetails":[{"ProductCode":"${ma_hh_mua}","Uuid":"5b${ui_id}d92","ProductId":${hh_mua_id},"Discount":0,"IsBatchExpireControl":false,"OrderDetailId":0,"IsMaster":true,"Quantity":${so_luong_hh},"Price":${gia_hh_mua}},{"Uuid":"612${ui_id}0c94","ProductCode":"${ma_hh_km_2}","Price":${gia_hh_km_2},"ProductId":${hh_km_2_id},"IsMaster":true,"Discount":${discount_2},"Quantity":${so_luong_km_2},"OrderDetailId":0,"SalePromotionId":${promotion_id_2},"IsBatchExpireControl":false},{"Uuid":"0e${ui_id}a5e6","Discount":${gia_hh_km_1},"Price":${gia_hh_km_1},"OrderDetailId":0,"IsBatchExpireControl":false,"ProductId":${hh_km_1_id},"IsMaster":true,"ProductCode":"${ma_hh_km_1}","Quantity":${so_luong_km_1},"SalePromotionId":${promotion_id_1}}],"InvoicePromotions":[{"PromotionInfo":"${promotion_name_2}: Tổng tiền hàng từ ${invoice_value_2} giảm ${discount_2} cho ${so_luong_km_2} ${ten_hh_km_2} được áp dụng KM trên hoá đơn","SalePromotionId":${sale_id_2},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_2},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ ${invoice_value_2} giảm ${discount_2} cho ${so_luong_km_2} ${ten_hh_km_2} được áp dụng KM trên hoá đơn","InvoiceId":0,"Type":3,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":1,"TargetProductId":0,"TargetType":0,"Discount":0},{"PromotionInfo":"${promotion_name_1}: Tổng tiền hàng từ ${invoice_value_1} tặng ${so_luong_km_1} ${ten_hh_km_1} cho hoá đơn","SalePromotionId":${sale_id_1},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_1},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ ${invoice_value_1} tặng ${so_luong_km_1} ${ten_hh_km_1} cho hoá đơn","InvoiceId":0,"Type":2,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":1,"TargetProductId":0,"TargetType":0,"Discount":0}],"DeliveryDetail":{"SenderLocationId":0,"Length":1,"Weight":500,"Height":1,"Address":"","UseDefaultPartner":false,"SenderAddress":"1","OrderService":"","SenderMobile":"0374656378","Status":1,"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_km_2}\\",\\"quantity\\":${so_luong_km_2}},{\\"name\\":\\"${ten_hh_km_1}\\",\\"quantity\\":${so_luong_km_1}}]","SenderWardId":0,"Width":1,"Price":0,"Receiver":"${cust_name}","TotalPrice":${tien_hang},"UsingPriceCod":1,"Type":0},"BranchId":${BRANCH_ID},"Payments":[{"Method":"Transfer","Amount":${tien_hang},"Id":-1}],"SaleChannelId":${sale_ch_id},"CustomerId":${cust_id},"TotalPaymentInvoice":${tien_hang},"UsingCod":1,"FromFbPos":true,"PaymingAmount":${tien_hang},"Discount":0,"PriceBookId":0,"TotalInvoice":${tien_hang},"Total":${tien_hang},"SoldById":${sold_id}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile gộp KM hàng hóa Mua hàng giảm giá hàng và KM hóa đơn giảm giá hàng
    [Documentation]    Example: Tạo hóa đơn với hàng hóa A (tổng tiền hàng thỏa mãn đk khuyến mại) áp dụng KM hàng hóa (Mua hàng giảm giá hàng theo vnđ) cho hàng B
    ...     và KM hóa đơn (giảm giá hàng theo %) cho hàng C
    ...       ${ma_hh_km_1} - KM hàng hóa Mua hàng giảm giá hàng      ${ma_hh_km_2} - hàng hóa giảm giá
    ...       ${promotion_code_1}= KM hàng hóa Mua hàng giảm giá hàng      ${promotion_code_2}= KM hóa đơn giảm giá hàng
    [Arguments]      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### hàng KM 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_1}
    ${ten_hh_km_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_1_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### HÀNG km 2
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_2}
    ${ten_hh_km_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_2_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1 - KM hàng hóa - giảm giá hh
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${discount_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ###
    # Lấy thông tin khuyến mại trong mã KM 2 - KM hóa đơn - giảm giá hh
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${invoice_value}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['InvoiceValue']}
    ${invoice_value_2}     Convert To Integer      ${invoice_value}
    ${discount_ratio}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscountRatio']}
    ${discount_2}    evaluate     ${discount_ratio}*${gia_hh_km_2}/100
    #Tính tiền
    ${tien_hh2}     evaluate    (${gia_hh_km_2}-${discount_2})*${so_luong_km_2}
    ${tien_hh1}     evaluate    (${gia_hh_km_1}-${discount_1})*${so_luong_km_1}
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})+${tien_hh2}+${tien_hh1}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"SoldById":${sold_id},"DeliveryDetail":{"Weight":500,"Type":0,"UsingPriceCod":1,"OrderService":"","UseDefaultPartner":false,"Width":1,"Address":"","Height":1,"Receiver":"${cust_name}","Length":1,"SenderMobile":"","SenderLocationId":0,"SenderAddress":"1","TotalPrice":${tien_hang},"Status":1,"SenderWardId":0,"Price":0,"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_km_1}\\",\\"quantity\\":${so_luong_km_1}},{\\"name\\":\\"${ten_hh_km_2}\\",\\"quantity\\":${so_luong_km_2}}]"},"TotalPaymentInvoice":${tien_hang},"Discount":0,"PriceBookId":0,"Total":${tien_hang},"SaleChannelId":${sale_ch_id},"Payments":[{"Method":"Transfer","Id":-1,"Amount":${tien_hang}}],"CustomerId":${cust_id},"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_1} cho ${so_luong_km_1} ${ten_hh_km_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_km_1_id}","Type":5,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_km_1_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_1} cho ${so_luong_km_1} ${ten_hh_km_1}","AttachedProducts":[],"Discount":${discount_1},"RelatedCategoryIds":"","ProductQty":${so_luong_hh}},{"PromotionInfo":"${promotion_name_2}: Tổng tiền hàng từ ${invoice_value_2} giảm ${discount_ratio}% cho ${so_luong_km_2} ${ten_hh_km_2} được áp dụng KM trên hoá đơn","SalePromotionId":${sale_id_2},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_2},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ ${invoice_value_2} giảm ${discount_ratio}% cho ${so_luong_km_2} ${ten_hh_km_2} được áp dụng KM trên hoá đơn","InvoiceId":0,"Type":3,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":1,"TargetProductId":0,"TargetType":0,"Discount":0}],"TotalInvoice":${tien_hang},"BranchId":${BRANCH_ID},"UsingCod":1,"FromFbPos":true,"Uuid":"e7${ui_id}cf","PaymingAmount":${tien_hang},"InvoiceDetails":[{"OrderDetailId":0,"IsMaster":true,"Discount":0,"Price":${gia_hh_mua},"Quantity":${so_luong_hh},"Uuid":"36${ui_id}3f","ProductCode":"${ma_hh_mua}","IsBatchExpireControl":false,"ProductId":${hh_mua_id}},{"Quantity":${so_luong_km_1},"Uuid":"c3e${ui_id}2003","SalePromotionId":${promotion_id_1},"ProductCode":"${ma_hh_km_1}","IsMaster":true,"ProductId":${hh_km_1_id},"IsBatchExpireControl":false,"OrderDetailId":0,"Price":${gia_hh_km_1},"Discount":${discount_1}},{"ProductCode":"${ma_hh_km_2}","Discount":${discount_2},"SalePromotionId":${promotion_id_2},"IsMaster":true,"Price":${gia_hh_km_2},"Uuid":"26${ui_id}8e","OrderDetailId":0,"IsBatchExpireControl":false,"ProductId":${hh_km_2_id},"Quantity":${so_luong_km_2}}]}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile áp dụng KM hóa đơn tặng hai hàng hóa
    [Documentation]    Example: Tạo hóa đơn với hàng hóa A (tổng tiền hàng thỏa mãn đk khuyến mại) giảm giá hàng sẽ được tặng kèm 2 hàng hóa
    [Arguments]      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}      ${promotion_code}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### hàng tặng 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_1}
    ${ten_hh_km_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_1_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### HÀNG tặng 2
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km_2}
    ${ten_hh_km_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_2_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM tặng 2 hàng hóa
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${invoice_value}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['InvoiceValue']}
    ${invoice_value_1}     Convert To Integer      ${invoice_value}
    ###
    #Tính tiền
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"UsingCod":1,"InvoiceDetails":[{"Discount":0,"Quantity":${so_luong_hh},"OrderDetailId":0,"IsBatchExpireControl":false,"IsMaster":true,"ProductId":${hh_mua_id},"Price":${gia_hh_mua},"ProductCode":"${ma_hh_mua}","Uuid":"37${ui_id}4f"},{"Discount":${gia_hh_km_1},"Quantity":${so_luong_km_1},"IsMaster":true,"Uuid":"ce${ui_id}264a","OrderDetailId":0,"ProductCode":"${ma_hh_km_1}","Price":${gia_hh_km_1},"SalePromotionId":${promotion_id_1},"ProductId":${hh_km_1_id},"IsBatchExpireControl":false},{"Quantity":${so_luong_km_2},"SalePromotionId":${promotion_id_1},"OrderDetailId":0,"Uuid":"a${ui_id}ac","ProductId":${hh_km_2_id},"ProductCode":"${ma_hh_km_2}","Price":${gia_hh_km_2},"IsBatchExpireControl":false,"Discount":${gia_hh_km_2},"IsMaster":true}],"Payments":[{"Id":-1,"Amount":${tien_hang},"Method":"Transfer"}],"CustomerId":${cust_id},"SaleChannelId":${sale_ch_id},"Total":${tien_hang},"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Tổng tiền hàng từ ${invoice_value_1} tặng ${so_luong_km_1} ${ten_hh_km_1}, ${so_luong_km_2} ${ten_hh_km_2} cho hoá đơn","SalePromotionId":${sale_id_1},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_1},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ ${invoice_value_1} tặng ${so_luong_km_1} ${ten_hh_km_1}, ${so_luong_km_2} ${ten_hh_km_2} cho hoá đơn","InvoiceId":0,"Type":2,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":2,"TargetProductId":0,"TargetType":0,"Discount":0}],"BranchId":${BRANCH_ID},"SoldById":${sold_id},"DeliveryDetail":{"Price":0,"Receiver":"${cust_name}","Weight":500,"UseDefaultPartner":false,"OrderService":"","SenderMobile":"","Type":0,"Status":1,"Length":1,"SenderWardId":0,"Width":1,"Height":1,"Address":"","TotalPrice":${tien_hang},"SenderAddress":"1","Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_km_1}\\",\\"quantity\\":${so_luong_km_1}},{\\"name\\":\\"${ten_hh_km_2}\\",\\"quantity\\":${so_luong_km_2}}]","UsingPriceCod":1,"SenderLocationId":0},"Discount":0,"FromFbPos":true,"TotalPaymentInvoice":${tien_hang},"PriceBookId":0,"Uuid":"85${ui_id}65c","TotalInvoice":${tien_hang},"PaymingAmount":${tien_hang}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile nằm trong CTKM là hàng hóa thuộc nhóm hàng cha được tích điểm
    [Documentation]    Example: Tạo hóa đơn với hàng hóa A (tổng tiền hàng thỏa mãn đk khuyến mại) giảm giá hàng sẽ được tặng kèm 2 hàng hóa
    [Arguments]      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${promotion_code}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM tặng 2 hàng hóa
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${GiftPointRatio}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['GiftPointRatio']}
    ###
    #Tính tiền
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"CustomerId":${cust_id},"SaleChannelId":${sale_ch_id},"Discount":0,"BranchId":${BRANCH_ID},"TotalInvoice":${tien_hang},"Total":${tien_hang},"UsingCod":1,"DeliveryDetail":{"Receiver":"${cust_name}","Weight":500,"SenderLocationId":0,"Price":0,"Status":1,"Length":1,"SenderAddress":"1","Type":0,"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}}]","SenderMobile":"","Width":1,"UseDefaultPartner":false,"TotalPrice":${tien_hang},"Height":1,"SenderWardId":0,"UsingPriceCod":1,"Address":"","OrderService":""},"Payments":[{"Id":-1,"Method":"Transfer","Amount":${tien_hang}}],"SoldById":${sold_id},"InvoiceDetails":[{"Price":${gia_hh_mua},"ProductCode":"${ma_hh_mua}","Discount":0,"Quantity":${so_luong_hh},"OrderDetailId":0,"SalePromotionId":${sale_id_1},"IsBatchExpireControl":false,"IsMaster":true,"ProductId":${hh_mua_id},"Uuid":"6${ui_id}f6"}],"PaymingAmount":${tien_hang},"FromFbPos":true,"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${GiftPointRatio}% điểm","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":1,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":7,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"GiftPointRatio":${GiftPointRatio},"PrintPromotionInfo":"Mua ${ma_hh_mua} ${ten_hh_mua} được cộng ${GiftPointRatio}% điểm","AttachedProducts":[],"Discount":0,"RelatedCategoryIds":"","ProductQty":1}],"TotalPaymentInvoice":${tien_hang},"PriceBookId":0,"Uuid":"03${ui_id}17"}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile được tặng điểm cho hàng hóa thường
    [Documentation]    Example: Tạo hóa đơn với hàng hóa A (tổng tiền hàng thỏa mãn đk khuyến mại) giảm giá hàng sẽ được tặng kèm 2 hàng hóa
    [Arguments]      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${promotion_code}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM tặng 2 hàng hóa
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${gift_point}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['GiftPoint']}
    ###
    #Tính tiền
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"FromFbPos":true,"Total":${tien_hang},"Payments":[{"Amount":${tien_hang},"Method":"Transfer","Id":-1}],"Discount":0,"BranchId":${BRANCH_ID},"PaymingAmount":${tien_hang},"UsingCod":1,"TotalPaymentInvoice":${tien_hang},"SoldById":${sold_id},"Uuid":"b${ui_id}4f1","PriceBookId":0,"TotalInvoice":${tien_hang},"DeliveryDetail":{"OrderService":"","SenderAddress":"1","Width":1,"WardName":"","ContactNumber":"","Status":1,"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}}]","SenderLocationId":0,"Type":0,"Length":1,"Receiver":"${cust_name}","SenderWardId":0,"Weight":500,"SenderMobile":"","UseDefaultPartner":false,"TotalPrice":${tien_hang},"Height":1,"UsingPriceCod":1,"Price":0,"Address":""},"InvoiceDetails":[{"ProductCode":"${ma_hh_mua}","IsBatchExpireControl":false,"IsMaster":true,"ProductId":${hh_mua_id},"Uuid":"7df${ui_id}796","Price":${gia_hh_mua},"Discount":0,"Quantity":${so_luong_hh},"OrderDetailId":0,"SalePromotionId":${sale_id_1}}],"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${gift_point} điểm","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":1,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":7,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${gift_point} điểm","GiftPoint":${gift_point},"AttachedProducts":[],"Discount":0,"RelatedCategoryIds":"","ProductQty":1}],"CustomerId":${cust_id},"SaleChannelId":${sale_ch_id}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile được tặng điểm theo điểm cộng + % cho hàng hóa thường
    [Documentation]     ${promotion_code_1} Là mã KM cộng điểm theo điểm, ${promotion_code_2}    là KM cộng điểm theo %
    [Arguments]      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${promotion_code_1}     ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại Cộng điểm
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${gift_point}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['GiftPoint']}
    ###
    # Lấy thông tin khuyến mại Cộng điểm %
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${GiftPointRatio}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['GiftPointRatio']}
    #Tính tiền
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"SaleChannelId":${sale_ch_id},"InvoicePromotions":[{"PromotionInfo":"${promotion_name_2}: Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${GiftPointRatio}% điểm","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":1,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":7,"DiscountRatio":0,"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"GiftPointRatio":${GiftPointRatio},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${GiftPointRatio}% điểm","AttachedProducts":[],"Discount":0,"RelatedCategoryIds":"","ProductQty":1},{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${gift_point} điểm","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":1,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":7,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${gift_point} điểm","GiftPoint":${gift_point},"AttachedProducts":[],"Discount":0,"RelatedCategoryIds":"","ProductQty":1}],"BranchId":${BRANCH_ID},"UsingCod":1,"TotalPaymentInvoice":${tien_hang},"Payments":[{"Method":"Transfer","Id":-1,"Amount":${tien_hang}}],"Discount":0,"Total":${tien_hang},"CustomerId":${cust_id},"SoldById":${sold_id},"DeliveryDetail":{"Type":0,"Price":0,"TotalPrice":${tien_hang},"SenderWardId":0,"SenderMobile":"","Receiver":"${cust_name}","ContactNumber":"","Address":"","UseDefaultPartner":false,"SenderAddress":"1","Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}}]","Weight":500,"WardName":"","UsingPriceCod":1,"SenderLocationId":0,"Status":1,"OrderService":"","Length":1,"Width":1,"Height":1},"InvoiceDetails":[{"Uuid":"5${ui_id}03","Quantity":${so_luong_hh},"ProductId":${hh_mua_id},"Price":${gia_hh_mua},"SalePromotionId":${sale_id_1},"Discount":0,"OrderDetailId":0,"IsBatchExpireControl":false,"ProductCode":"${ma_hh_mua}","IsMaster":true}],"PriceBookId":0,"Uuid":"63${ui_id}e5c2","TotalInvoice":${tien_hang},"PaymingAmount":${tien_hang},"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile Áp dụng gộp CTKM giá bán theo số lượng mua + CTKM tích điểm
    [Documentation]     ${promotion_code_1} Là mã KM giảm giá theo số lượng mua, ${promotion_code_2}    là KM cộng điểm
    [Arguments]      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${promotion_code_1}     ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại giảm giá theo số lượng mua
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    ###
    # Lấy thông tin khuyến mại Cộng điểm theo điểm
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${gift_point}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['GiftPoint']}
    #Tính tiền
    ${tien_hang}    evaluate     ${so_luong_hh}*(${gia_hh_mua}-${discount})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"FromFbPos":true,"SoldById":${sold_id},"InvoiceDetails":[{"OrderDetailId":0,"Discount":${discount},"Quantity":${so_luong_hh},"SalePromotionId":${sale_id_1},"IsBatchExpireControl":false,"ProductCode":"${ma_hh_mua}","IsMaster":true,"Uuid":"31${ui_id}df","Price":${gia_hh_mua},"ProductId":${hh_mua_id}}],"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":8,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount}","AttachedProducts":[],"Discount":${discount},"RelatedCategoryIds":"","ProductQty":1},{"PromotionInfo":"${promotion_name_2}: Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${gift_point} điểm","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":1,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":7,"DiscountRatio":0,"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${gift_point} điểm","GiftPoint":${gift_point},"AttachedProducts":[],"Discount":0,"RelatedCategoryIds":"","ProductQty":1}],"Discount":0,"CustomerId":${cust_id},"PaymingAmount":${tien_hang},"SaleChannelId":${sale_ch_id},"DeliveryDetail":{"SenderLocationId":0,"Status":1,"Height":1,"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}}]","Receiver":"${cust_name}","Address":"","SenderWardId":0,"Price":0,"Type":0,"UseDefaultPartner":false,"WardName":"","TotalPrice":${tien_hang},"SenderMobile":"","ContactNumber":"","Weight":500,"SenderAddress":"1","UsingPriceCod":1,"Width":1,"OrderService":"","Length":1},"Uuid":"cd${ui_id}a37","Total":${tien_hang},"TotalInvoice":${tien_hang},"PriceBookId":0,"UsingCod":1,"BranchId":${BRANCH_ID},"TotalPaymentInvoice":${tien_hang},"Payments":[{"Id":-1,"Amount":${tien_hang},"Method":"Transfer"}]}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile Áp dụng gộp CTKM tặng hàng + CTKM tích điểm
    [Documentation]     ${promotion_code_1} Là mã KM tặng hàng, ${promotion_code_2}    là KM tích điểm cộng điểm
    [Arguments]      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_tang}     ${so_luong_hh_tang}     ${promotion_code_1}     ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### data hàng hóa tặng
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_tang}
    ${ten_hh_tang}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_tang_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_tang}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại tặng hàng
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ###
    # Lấy thông tin khuyến mại Cộng điểm theo điểm
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${gift_point}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['GiftPoint']}
    #Tính tiền
    ${tien_hang}    evaluate     ${so_luong_hh}*${gia_hh_mua}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"SoldById":${sold_id},"CustomerId":${cust_id},"PriceBookId":0,"DeliveryDetail":{"SenderLocationId":0,"SenderWardId":0,"UseDefaultPartner":false,"Weight":500,"WardName":"","Price":0,"Width":1,"Address":"","Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_tang}\\",\\"quantity\\":${so_luong_hh_tang}}]","TotalPrice":${tien_hang},"Length":1,"OrderService":"","Type":0,"Receiver":"${cust_name}","SenderAddress":"1","ContactNumber":"","UsingPriceCod":1,"SenderMobile":"","Height":1,"Status":1},"InvoiceDetails":[{"SalePromotionId":${sale_id_2},"IsMaster":true,"OrderDetailId":0,"IsBatchExpireControl":false,"ProductId":${hh_mua_id},"Quantity":${so_luong_hh},"Discount":0,"ProductCode":"${ma_hh_mua}","Uuid":"87${ui_id}0","Price":${gia_hh_mua}},{"ProductCode":"${ma_hh_tang}","ProductId":${hh_tang_id},"Quantity":${so_luong_hh_tang},"IsMaster":true,"OrderDetailId":0,"Price":${gia_hh_tang},"SalePromotionId":${promotion_id_1},"IsBatchExpireControl":false,"Uuid":"f4${ui_id}aea","Discount":${gia_hh_tang}}],"Total":${tien_hang},"TotalInvoice":${tien_hang},"TotalPaymentInvoice":${tien_hang},"UsingCod":1,"Payments":[{"Id":-1,"Method":"Transfer","Amount":${tien_hang}}],"PaymingAmount":${tien_hang},"Discount":0,"BranchId":${BRANCH_ID},"InvoicePromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} tặng 1 ${ten_hh_tang}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":6,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} tặng 1 ${ten_hh_tang}","AttachedProducts":[],"Discount":0,"RelatedCategoryIds":"","ProductQty":${so_luong_hh}},{"PromotionInfo":"${promotion_name_2}: Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${gift_point} điểm","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":1,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":7,"DiscountRatio":0,"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${gift_point} điểm","GiftPoint":${gift_point},"AttachedProducts":[],"Discount":0,"RelatedCategoryIds":"","ProductQty":1}],"SaleChannelId":${sale_ch_id},"Uuid":"e${ui_id}f","FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn mobile Áp dụng gộp CTKM hóa đơn giảm giá hàng + CTKM tích điểm
    [Documentation]     ${promotion_code_1} Là mã KM hóa đơn giảm giá hàng, ${promotion_code_2}    là KM tích điểm cộng điểm
    [Arguments]      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km}     ${so_luong_hh_km}     ${promotion_code_1}     ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${cust_name}   set variable     ${resp1.json()['Name']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### data hàng hóa tặng
    ${sp1_inf}          Lấy thông tin hàng hóa KV     ${ma_hh_km}
    ${ten_hh_km}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_km_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_km}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại giảm giá hóa đơn
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    ${invoice_value}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['InvoiceValue']}
    ${invoice_value}    convert to integer    ${invoice_value}
    ###
    # Lấy thông tin khuyến mại Cộng điểm theo điểm
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${gift_point}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['GiftPoint']}
    #Tính tiền
    ${tien_hang_km}    evaluate    ${gia_hh_km}-${discount}
    ${tien_hang}    evaluate     (${so_luong_hh}*${gia_hh_mua})+(${so_luong_hh_km}*${tien_hang_km})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Invoice":{"Total":${tien_hang},"Uuid":"${ui_id}","SaleChannelId":${sale_ch_id},"InvoiceDetails":[{"OrderDetailId":0,"ProductCode":"${ma_hh_mua}","Quantity":${so_luong_hh},"SalePromotionId":${sale_id_2},"Uuid":"${ui_id}","Discount":0,"IsBatchExpireControl":false,"IsMaster":true,"Price":${gia_hh_mua},"ProductId":${hh_km_id}},{"Price":${gia_hh_km},"Uuid":"${ui_id}","ProductCode":"${ma_hh_km}","IsMaster":true,"ProductId":${hh_mua_id},"OrderDetailId":0,"IsBatchExpireControl":false,"Discount":${discount},"Quantity":${so_luong_hh_km},"SalePromotionId":${promotion_id_1}}],"SoldById":${sold_id},"PriceBookId":0,"UsingCod":1,"Payments":[{"Id":-1,"Amount":${tien_hang},"Method":"Transfer"}],"DeliveryDetail":{"Products":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_km}\\",\\"quantity\\":${so_luong_hh_km}}]","Type":0,"TotalPrice":${tien_hang},"SenderAddress":"1","Address":"","Width":1,"SenderLocationId":0,"ContactNumber":"","Height":1,"UsingPriceCod":1,"UseDefaultPartner":false,"Receiver":"${cust_name}","Weight":500,"Price":0,"SenderMobile":"","SenderWardId":0,"WardName":"","OrderService":"","Length":1,"Status":1},"CustomerId":${cust_id},"TotalPaymentInvoice":${tien_hang},"Discount":0,"FromFbPos":true,"BranchId":${BRANCH_ID},"PaymingAmount":${tien_hang},"InvoicePromotions":[{"PromotionInfo":"${promotion_name_2}: Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${gift_point} điểm","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":1,"ProductId":${hh_km_id},"TargetType":1,"RelatedProductIds":"${hh_km_id}","Type":7,"DiscountRatio":0,"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_km_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} được cộng ${gift_point} điểm","GiftPoint":${gift_point},"AttachedProducts":[],"Discount":0,"RelatedCategoryIds":"","ProductQty":1},{"PromotionInfo":"${promotion_name_1}: Tổng tiền hàng từ ${invoice_value} giảm ${discount} cho ${so_luong_hh_km} ${ten_hh_km} được áp dụng KM trên hoá đơn","SalePromotionId":${sale_id_1},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_1},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ ${invoice_value} giảm ${discount} cho ${so_luong_hh_km} ${ten_hh_km} được áp dụng KM trên hoá đơn","InvoiceId":0,"Type":3,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":1,"TargetProductId":0,"TargetType":0,"Discount":0}],"TotalInvoice":${tien_hang}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request     lolo1    /invoices?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}