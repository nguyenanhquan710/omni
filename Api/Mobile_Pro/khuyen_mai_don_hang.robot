*** Settings ***
Resource          ../api_access.robot
Resource          ../Pos_Online/api_facebook_pos.robot
Resource          ../../Common/Prepare/Hang_hoa/Sources/thietlap.robot
Resource          ../Facebook/api_chuong_trinh_khuyen_mai.robot
Resource          ../api_dathang.robot
*** Variables ***
*** Keywords ***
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

Tạo đơn hàng thường thuộc CTKM giảm giá VNĐ 1 dòng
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
    ${data}     set variable     {"Order":{"CustomerId":${cust_id},"Extra":"{\\"Amount\\":0,\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"}}","OrderPromotions":[{"PromotionInfo":"${promotion_name}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":0,"Type":1,"DiscountRatio":0,"PromotionId":${promotion_id},"SalePromotionId":${sale_id},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":-1,"GiftPointRatio":0,"GiftPoint":0,"PrintPromotionInfo":"${promotion_name}","AttachedProducts":[],"Discount":${discount},"RelatedCategoryIds":"","ProductQty":0}],"PaymingAmount":0,"Discount":${discount},"PriceBookId":0,"BranchId":${BRANCH_ID},"Total":${tien_hang},"FromFbPos":true,"UsingCod":0,"Status":0,"TotalInvoice":${tien_hang},"SaleChannelId":${sale_ch_id},"TotalPaymentInvoice":${tien_hang},"OrderDetails":[{"ProductId":${product_id},"ProductCode":"${ma_hh_mua}","OrderDetailId":0,"IsMaster":true,"Uuid":"7c${ui_id}205","Quantity":${so_luong_hh},"Discount":0,"IsBatchExpireControl":false,"Price":${base_price}}],"Uuid":"843${ui_id}ae0","SoldById":${sold_id}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn hàng có KM hàng hóa hàng tặng hàng và giảm giá hóa đơn theo VNĐ nhiều dòng
    [Documentation]    ${promotion_code_1} là mã giảm giá hàng hóa (hàng tặng hàng), ${promotion_code_2} mã giảm giá hóa đơn theo vnđ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang}    ${promotion_code_1}    ${promotion_code_2}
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
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    #### data hàng hóa tặng
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_tang}
    ${hh_tang_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_tang}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${prereq_quantity}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['PrereqQuantity']}
    ${received_quantity}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['ReceivedQuantity']}
    # Lấy thông tin khuyến mại trong mã KM 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_2}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['Discount']}
    #Tính tiền
    ${tien_hang_truoc_km}    evaluate     (${gia_hh_mua}*${so_luong_hh})
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${discount_2}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     set variable     {"Order":{"FromFbPos":true,"Discount":${discount_2},"OrderPromotions":[{"PromotionInfo":"${promotion_name_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_tang_id}","Type":6,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_tang_id},"GiftPointRatio":0,"PrintPromotionInfo":"${promotion_name_1}","GiftPoint":0,"AttachedProducts":[],"Discount":0,"RelatedCategoryIds":"","ProductQty":${prereq_quantity}},{"PromotionInfo":"${promotion_name_2}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":0,"Type":1,"DiscountRatio":0,"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":-1,"GiftPointRatio":0,"GiftPoint":0,"PrintPromotionInfo":"${promotion_name_2}","AttachedProducts":[],"Discount":${discount_2},"RelatedCategoryIds":"","ProductQty":0}],"TotalPaymentInvoice":${tien_hang},"Uuid":"4d1${ui_id}34","OrderDetails":[{"IsBatchExpireControl":false,"ProductId":${hh_tang_id},"Quantity":${so_luong_hh},"Price":${gia_hh_mua},"IsMaster":true,"ProductCode":"${ma_hh_mua}","Uuid":"d7${ui_id}708","Discount":0,"OrderDetailId":0},{"Uuid":"aaf146${ui_id}408875","IsBatchExpireControl":false,"SalePromotionId":${promotion_id_1},"Quantity":${received_quantity},"PromotionParentProductId":${hh_mua_id},"ProductCode":"${ma_hh_tang}","OrderDetailId":0,"Discount":${gia_hh_tang},"IsMaster":true,"ProductId":${hh_mua_id},"Price":${gia_hh_mua}}],"UsingCod":0,"PriceBookId":0,"BranchId":${BRANCH_ID},"TotalInvoice":${tien_hang},"Total":${tien_hang},"Extra":"{\\"Amount\\":0,\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"}}","Status":0,"SoldById":${sold_id},"PaymingAmount":0,"CustomerId":${cust_id},"SaleChannelId":${sale_ch_id}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}


