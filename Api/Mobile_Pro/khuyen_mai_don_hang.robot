*** Settings ***
Resource          ../api_access.robot
Resource          ../Pos_Online/api_facebook_pos.robot
Resource          ../../Common/Prepare/Hang_hoa/Sources/thietlap.robot
Resource          ../Facebook/api_chuong_trinh_khuyen_mai.robot
Resource          ../api_dathang.robot
*** Variables ***
*** Keywords ***
Lấy chi tiết đơn đặt hàng
    [Documentation]    Chú ý chỉ lấy đc ds 20 đơn hàng mới nhất trong DS đơn
    [Arguments]    ${ma_don_hang}
    ${resp}    Lấy danh sách đơn đặt hàng tại màn hình Đơn hàng
    ${id_lst}    get value from json    ${resp.json()}     $..Data[?(@.Code=='${ma_don_hang}')].Id
    ${id_don_hang}    set variable    ${id_lst}[0]
    ${path}    set variable    /orders/${id_don_hang}?Includes=User%2CBranch%2CSeller%2CCustomer
    ${headers}    Create Dictionary      Authorization=${bearertoken}     branchid=${BRANCH_ID}    Content-type=application/json     retailer=${RETAILER_NAME}    App=iOS-fbpos-1.58.0
    Create Session    lolo1     ${API_URL_MOBILE}    headers=${headers}    verify=True      timeout=${timeout}     max_retries=${max_retries}
    ${response}     Get Request    lolo1      ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Lấy danh sách đơn đặt hàng tại màn hình Đơn hàng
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

Tạo đơn hàng có KM hàng hóa mua hàng tặng hàng theo nhóm hàng hóa
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}    ${ma_hh_tang_2}       ${promotion_code}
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
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    #### data hàng hóa tặng 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_tang_1}
    ${hh_tang_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_tang_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_tang_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    #### data hàng hóa tặng 2
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_tang_2}
    ${hh_tang_id_2}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_tang_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_tang_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    #Tính tiền
    ${tien_hang}    evaluate     (${gia_hh_mua}*${so_luong_hh})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     set variable     {"Order":{"Total":${tien_hang},"BranchId":${BRANCH_ID},"DeliveryDetail":{"UsingPriceCod":1,"SenderAddress":"1","Status":1,"UseDefaultPartner":false,"DeliveryDetail":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_tang_1}\\",\\"quantity\\":1},{\\"name\\":\\"${ten_hh_tang_2}\\",\\"quantity\\":2}]","SenderWardId":0,"SenderMobile":"","TotalPrice":${tien_hang},"Price":0,"Height":1,"SenderLocationId":0,"Type":0,"Address":"","Receiver":"McVPb","OrderService":"","Length":1,"Width":1,"Weight":500},"PriceBookId":0,"SoldById":${sold_id},"UsingCod":1,"OrderDetails":[{"IsMaster":true,"Quantity":${so_luong_hh},"OrderDetailId":0,"Price":${gia_hh_mua},"Uuid":"4081115e-${ui_id}fae5e97eb","ProductId":${hh_mua_id},"ProductCode":"${ma_hh_tang_1}","Discount":0,"IsBatchExpireControl":false},{"SalePromotionId":${sale_id_1},"Uuid":"3fbd6eeb${ui_id}-095ade8a8844","Discount":${gia_hh_tang_1},"ProductCode":"${ma_hh_tang_1}","IsMaster":true,"IsBatchExpireControl":false,"Price":${gia_hh_tang_1},"ProductId":${hh_tang_id},"Quantity":1,"OrderDetailId":0},{"IsBatchExpireControl":false,"Price":${gia_hh_tang_2},"SalePromotionId":${sale_id_1},"OrderDetailId":0,"IsMaster":true,"Uuid":"6bc59${ui_id}2e00","Discount":${gia_hh_tang_2},"ProductCode":"${ma_hh_tang_2}","Quantity":2,"ProductId":${hh_tang_id_2}}],"PaymingAmount":${tien_hang},"Extra":"{\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"},\\"Amount\\":${tien_hang},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"}}","Payments":[{"Id":-1,"Method":"Transfer","Amount":${tien_hang}}],"Uuid":"37dfb84e${ui_id}b829f0f2","Status":0,"OrderPromotions":[{"PromotionInfo":"CTKM 19342 MOBILE tặng hh theo nhóm: Mua 3 ${ten_hh_mua} tặng 1 ${ten_hh_tang_1}, 2 ${ten_hh_tang_2}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":6,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua 3 ${ten_hh_mua} tặng 1 ${ten_hh_tang_1}, 2 ${ten_hh_tang_2}","AttachedProducts":[],"Discount":0,"RelatedCategoryIds":"","ProductQty":${so_luong_hh}}],"TotalPaymentInvoice":${tien_hang},"SaleChannelId":${sale_ch_id},"TotalInvoice":${tien_hang},"CustomerId":${cust_id},"Discount":0,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn hàng có KM hàng hóa mua hàng tặng hàng theo nhóm hàng hóa có số lượng hàng tặng nhỏ hơn yêu cầu
    [Documentation]    ${promotion_name}: ${ten_hh_mua} tặng 1 ${gia_hh_tang_1}
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}     ${so_luong_hh_tang}      ${promotion_code}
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
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    #### data hàng hóa tặng 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_tang_1}
    ${hh_tang_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_tang_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_tang_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    #Tính tiền
    ${tien_hang}    evaluate     (${gia_hh_mua}*${so_luong_hh})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     set variable     {"Order":{"Extra":"{\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"},\\"Amount\\":${tien_hang},\\"PriceBookId\\":{\\"Name\\":\\"Bảng giá chung\\",\\"Id\\":0}}","OrderDetails":[{"Quantity":${so_luong_hh},"IsBatchExpireControl":false,"Uuid":"2f0${ui_id}6838","ProductId":${hh_mua_id},"Price":${gia_hh_mua},"IsMaster":true,"ProductCode":"${ma_hh_mua}","Discount":0,"OrderDetailId":0},{"IsBatchExpireControl":false,"SalePromotionId":${sale_id_1},"ProductId":${hh_tang_id},"Uuid":"f477${ui_id}18b","Quantity":${so_luong_hh_tang},"ProductCode":"${ma_hh_tang_1}","Discount":${gia_hh_tang_1},"IsMaster":true,"Price":${gia_hh_tang_1},"OrderDetailId":0}],"CustomerId":${cust_id},"Payments":[{"Method":"Transfer","Amount":${tien_hang},"Id":-1}],"Status":0,"OrderPromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} tặng ${so_luong_hh_tang} ${ten_hh_tang_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":6,"DiscountRatio":0,"PromotionId":${sale_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} ${so_luong_hh_tang} ${ten_hh_tang_1}","AttachedProducts":[],"Discount":0,"RelatedCategoryIds":"","ProductQty":${so_luong_hh}}],"PriceBookId":0,"Uuid":"2ae${ui_id}22a","TotalInvoice":${tien_hang},"DeliveryDetail":{"WardName":"","Type":0,"Receiver":"","Height":1,"Width":1,"TotalPrice":${tien_hang},"SenderMobile":"","SenderLocationId":0,"Weight":500,"Address":"","DeliveryDetail":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_tang_1}\\",\\"quantity\\":${so_luong_hh_tang}}]","UsingPriceCod":1,"Price":0,"ContactNumber":"","Length":1,"SenderWardId":0,"UseDefaultPartner":false,"OrderService":"","SenderAddress":"1","Status":1},"Total":${tien_hang},"FromFbPos":true,"TotalPaymentInvoice":${tien_hang},"BranchId":${BRANCH_ID},"UsingCod":1,"SoldById":${sold_id},"SaleChannelId":${sale_ch_id},"PaymingAmount":${tien_hang},"Discount":0}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn đặt hàng mua hàng giảm giá hàng theo nhóm hàng hóa có nhân đôi theo số lượng mua VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}        ${promotion_code}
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
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    #### data hàng hóa tặng 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_tang_1}
    ${hh_tang_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_tang_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_tang_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    #Tính tiền
    ${tien_hang}    evaluate     ((${gia_hh_mua}+(${gia_hh_tang_1}-${discount}))*${so_luong_hh})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     set variable     {"Order":{"Status":0,"FromFbPos":true,"Discount":0,"SaleChannelId":${sale_ch_id},"Uuid":"cd713${ui_id}3dd77","Extra":"{\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"},\\"Amount\\":${tien_hang}}","CustomerId":${cust_id},"OrderPromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount} cho ${so_luong_hh} ${ten_hh_tang_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_tang_id}","Type":5,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_tang_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount} cho ${so_luong_hh} ${ten_hh_tang_1}","AttachedProducts":[],"Discount":${discount},"RelatedCategoryIds":"","ProductQty":${so_luong_hh}}],"SoldById":${sold_id},"PriceBookId":0,"PaymingAmount":${tien_hang},"BranchId":${BRANCH_ID},"DeliveryDetail":{"Type":0,"UsingPriceCod":1,"Address":"","Price":0,"Receiver":"Thiên Thiên","WardName":"","Weight":500,"Length":1,"Width":1,"SenderAddress":"1","DeliveryDetail":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_tang_1}\\",\\"quantity\\":${so_luong_hh}}]","UseDefaultPartner":false,"ContactNumber":"","Height":1,"SenderWardId":0,"SenderLocationId":0,"TotalPrice":${tien_hang},"Status":1,"SenderMobile":"","OrderService":""},"TotalPaymentInvoice":${tien_hang},"TotalInvoice":${tien_hang},"Total":${tien_hang},"UsingCod":1,"Payments":[{"Amount":${tien_hang},"Method":"Transfer","Id":-1}],"OrderDetails":[{"IsBatchExpireControl":false,"IsMaster":true,"Quantity":${so_luong_hh},"Uuid":"9cab${ui_id}6c895","ProductCode":"${ma_hh_mua}","OrderDetailId":0,"Discount":0,"Price":${gia_hh_mua},"ProductId":${hh_mua_id}},{"Uuid":"4b4${ui_id}3005","ProductId":${hh_tang_id},"OrderDetailId":0,"IsMaster":true,"IsBatchExpireControl":false,"Discount":${discount},"SalePromotionId":${promotion_id_1},"ProductCode":"${ma_hh_tang_1}","Price":${gia_hh_tang_1},"Quantity":${so_luong_hh}}]}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn đặt hàng mua hàng giảm giá hàng theo nhóm hàng hóa có nhân đôi theo số lượng mua %
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}     ${so_luong_hh_tang}      ${promotion_code}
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
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    #### data hàng hóa tặng 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_tang_1}
    ${hh_tang_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_tang_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_tang_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_ratio}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscountRatio']}
    #Tính tiền
    ${tien_km}    evaluate    (${discount_ratio}*${gia_hh_tang_1})/100
    ${tien_hang}    evaluate     (${gia_hh_mua}*${so_luong_hh})+((${gia_hh_tang_1}-${tien_km})*${so_luong_hh_tang})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Order":{"UsingCod":1,"SaleChannelId":${sale_ch_id},"BranchId":${BRANCH_ID},"DeliveryDetail":{"Height":1,"UsingPriceCod":1,"Status":1,"Length":1,"TotalPrice":${tien_hang},"UseDefaultPartner":false,"WardName":"","Address":"","Receiver":"","SenderWardId":0,"Type":0,"OrderService":"","Weight":500,"Price":0,"ContactNumber":"","SenderAddress":"1","SenderLocationId":0,"DeliveryDetail":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_tang_1}\\",\\"quantity\\":${so_luong_hh_tang}}]","Width":1,"SenderMobile":""},"FromFbPos":true,"SoldById":${sold_id},"TotalPaymentInvoice":${tien_hang},"CustomerId":${cust_id},"Total":${tien_hang},"PaymingAmount":${tien_hang},"PriceBookId":0,"TotalInvoice":${tien_hang},"Discount":0,"Extra":"{\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Amount\\":${tien_hang}}","OrderDetails":[{"ProductCode":"${ma_hh_mua}","Quantity":${so_luong_hh},"Discount":0,"Price":${gia_hh_mua},"ProductId":${hh_mua_id},"OrderDetailId":0,"IsMaster":true,"Uuid":"6d${ui_id}f3a","IsBatchExpireControl":false},{"IsBatchExpireControl":false,"Price":${gia_hh_tang_1},"Discount":${tien_km},"OrderDetailId":0,"Quantity":${so_luong_hh_tang},"Uuid":"8f54${ui_id}22f8b","ProductCode":"${ma_hh_tang_1}","SalePromotionId":${sale_id_1},"IsMaster":true,"ProductId":${hh_tang_id}}],"Payments":[{"Amount":${tien_hang},"Id":-1,"Method":"Transfer"}],"Uuid":"5b93${ui_id}0677","Status":0,"OrderPromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_ratio}% cho ${so_luong_hh_tang} ${ten_hh_tang_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":5,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_ratio}% cho ${so_luong_hh_tang} ${ten_hh_tang_1}","AttachedProducts":[],"Discount":${tien_km},"RelatedCategoryIds":"","ProductQty":${so_luong_hh}}]}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn đặt hàng mobile gộp giảm giá hàng hóa cho đơn đặt hàng theo VNĐ và %
    [Documentation]     ${promotion_code_1}    ${ma_hh_tang_1}     ${so_luong_hh_tang_1}    LÀ giảm giá theo VNĐ
    ...          ${promotion_code_2}     ${ma_hh_tang_2}     ${so_luong_hh_tang_2}     LÀ giảm giá theo %
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}     ${so_luong_hh_tang_1}
    ...      ${ma_hh_tang_2}     ${so_luong_hh_tang_2}     ${promotion_code_1}     ${promotion_code_2}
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
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    #### data hàng hóa tặng 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_tang_1}
    ${hh_tang_id_1}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_tang_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_tang_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    #### data hàng hóa tặng 2
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_tang_1}
    ${hh_tang_id_2}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_tang_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_tang_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    # Lấy thông tin khuyến mại trong mã KM 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_ratio}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscountRatio']}
    ${tien_km_2}      evaluate    (${discount_ratio}*${gia_hh_tang_2})/100
    #Tính tiền
    ${tien_hh1}    evaluate    (${gia_hh_tang_1}-${discount_1})*${so_luong_hh_tang_1}
    ${tien_hh2}    evaluate    (${discount_ratio}*${gia_hh_tang_2}*${so_luong_hh_tang_2})/100
    ${tien_hang}    evaluate     (${gia_hh_mua}*${so_luong_hh})+${tien_hh1}+${tien_hh2}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Order":{"PriceBookId":0,"SoldById":${sold_id},"PaymingAmount":${tien_hang},"UsingCod":1,"TotalPaymentInvoice":${tien_hang},"Payments":[{"Method":"Transfer","Amount":${tien_hang},"Id":-1}],"SaleChannelId":${sale_ch_id},"OrderPromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_1} cho ${so_luong_hh_tang_1} ${ten_hh_tang_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":5,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_1} cho ${so_luong_hh_tang_1} ${ten_hh_tang_1}","AttachedProducts":[],"Discount":${discount_1},"RelatedCategoryIds":"","ProductQty":${so_luong_hh}},{"PromotionInfo":"${promotion_name_2}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_ratio}% cho ${so_luong_hh_tang_2} ${ten_hh_tang_2}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":5,"DiscountRatio":0,"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_ratio}% cho ${so_luong_hh_tang_2} ${ten_hh_tang_2}","AttachedProducts":[],"Discount":${tien_km_2},"RelatedCategoryIds":"","ProductQty":${so_luong_hh}}],"FromFbPos":true,"DeliveryDetail":{"SenderMobile":"","Status":1,"Weight":500,"Height":1,"Address":"","WardName":"","Type":0,"Length":1,"Width":1,"Price":0,"OrderService":"","SenderAddress":"1","SenderLocationId":0,"UsingPriceCod":1,"ContactNumber":"","Receiver":"","UseDefaultPartner":false,"TotalPrice":${tien_hang},"SenderWardId":0,"DeliveryDetail":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}},{\\"name\\":\\"${ten_hh_tang_1}\\",\\"quantity\\":${so_luong_hh_tang_1}},{\\"name\\":\\"${ten_hh_tang_2}\\",\\"quantity\\":${so_luong_hh_tang_2}}]"},"CustomerId":${cust_id},"Total":${tien_hang},"Uuid":"${ui_id}","BranchId":${BRANCH_ID},"Status":0,"TotalInvoice":${tien_hang},"Extra":"{\\"Amount\\":${tien_hang},\\"PriceBookId\\":{\\"Name\\":\\"Bảng giá chung\\",\\"Id\\":0},\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"}}","Discount":0,"OrderDetails":[{"ProductId":${hh_mua_id},"IsBatchExpireControl":false,"Uuid":"673${ui_id}d4f","OrderDetailId":0,"Price":${gia_hh_mua},"Quantity":${so_luong_hh},"ProductCode":"${ma_hh_mua}","Discount":0,"IsMaster":true},{"Quantity":${so_luong_hh_tang_1},"IsMaster":true,"SalePromotionId":${promotion_id_1},"OrderDetailId":0,"Uuid":"ee${ui_id}dd","ProductId":${hh_tang_id_1},"ProductCode":"${ma_hh_tang_1}","Discount":${discount_1},"Price":${gia_hh_tang_1},"IsBatchExpireControl":false},{"IsBatchExpireControl":false,"ProductId":${hh_tang_id_2},"OrderDetailId":0,"Discount":${tien_km_2},"IsMaster":true,"Price":${gia_hh_tang_2},"Quantity":${so_luong_hh_tang_2},"Uuid":"ac54c${ui_id}a9b","ProductCode":"${ma_hh_tang_2}","SalePromotionId":${promotion_id_2}}]}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn đặt hàng mobile áp dụng gộp KM hóa đơn VNĐ và %
    [Documentation]     ${promotion_code_1}     ${promotion_name_1}: Tổng tiền hàng từ 100,000 giảm ${discount_1} cho hoá đơn
    ...     ${promotion_code_2}     Tổng tiền hàng từ 130,000 giảm ${discount_ratio}% cho hoá đơn
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code_1}     ${promotion_code_2}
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
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Discount']}
    # Lấy thông tin khuyến mại trong mã KM 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_ratio}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['DiscountRatio']}
    ${tien_km_2}      evaluate    (${discount_ratio}*${gia_hh_mua}*${so_luong_hh})/100
    #Tính tiền
    ${tien_km}    evaluate     ${tien_km_2}+${discount_1}
    ${tien_hang_truoc_km}    evaluate     ${gia_hh_mua}*${so_luong_hh}
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${tien_km}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Order":{"TotalInvoice":${tien_hang},"Total":${tien_hang},"BranchId":${BRANCH_ID},"SoldById":${sold_id},"Discount":${tien_km},"TotalPaymentInvoice":${tien_hang},"Status":0,"SaleChannelId":${sale_ch_id},"FromFbPos":true,"UsingCod":1,"DeliveryDetail":{"DeliveryDetail":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}}]","Width":1,"Receiver":"","Type":0,"UsingPriceCod":1,"SenderMobile":"","SenderWardId":0,"Price":0,"Weight":500,"TotalPrice":${tien_hang_truoc_km},"Length":1,"OrderService":"","Height":1,"Status":1,"WardName":"","Address":"","SenderAddress":"1","SenderLocationId":0,"UseDefaultPartner":false},"OrderPromotions":[{"PromotionInfo":"${promotion_name_1}: Tổng tiền hàng từ 100,000 giảm ${discount_1} cho hoá đơn","SalePromotionId":${sale_id_1},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_1},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ 100,000 giảm ${discount_1} cho hoá đơn","InvoiceId":0,"Type":1,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":0,"TargetProductId":0,"TargetType":0,"Discount":${discount_1}},{"PromotionInfo":"${promotion_name_2}: Tổng tiền hàng từ 130,000 giảm ${discount_ratio}% cho hoá đơn","SalePromotionId":${sale_id_2},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":5,"ProductId":0,"PromotionId":${promotion_id_2},"DiscountRatio":${discount_ratio},"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ 130,000 giảm ${discount_ratio}% cho hoá đơn","InvoiceId":0,"Type":1,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":0,"TargetProductId":0,"TargetType":0,"Discount":${tien_km_2}}],"PriceBookId":0,"Payments":[{"Id":-1,"Method":"Transfer","Amount":${tien_hang}}],"Uuid":"3d${ui_id}f34501a","CustomerId":${cust_id},"Extra":"{\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"},\\"Amount\\":${tien_hang}}","PaymingAmount":${tien_hang},"OrderDetails":[{"Quantity":${so_luong_hh},"IsBatchExpireControl":false,"Price":${gia_hh_mua},"ProductCode":"${ma_hh_mua}","Discount":0,"OrderDetailId":0,"Uuid":"78781e${ui_id}5a05","IsMaster":true,"ProductId":${hh_mua_id}}]}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn đặt hàng mobile áp dụng KM mua hàng giá bán theo số lượng mua và KM hóa đơn
    [Documentation]    ${promotion_code_1} mã giảm giá theo số lượng mua, ${promotion_code_2} mã giảm giá theo hóa đơn theo VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code_1}     ${promotion_code_2}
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
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    # Lấy thông tin khuyến mại trong mã KM 1 (khuyến mại mua hàng giảm giá theo số lượng mua
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Discount']}
    # Lấy thông tin khuyến mại trong mã KM 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    #tìm giảm giá theo số lượng mua
    ${so_luong}    get value from json     ${resp3.json()}     $..Data..PrereqQuantity
    ${prereq_quantity}    set variable if     ${so_luong_hh}>${so_luong}[0] and ${so_luong_hh}<${so_luong[1]}     ${so_luong}[0]      ${so_luong}[1]
    ${sale_id_2}    get value from json     ${resp3.json()}     $..SalePromotions[?(@.PrereqQuantity==${prereq_quantity})].Id
    ${sale_id_2}    set variable    ${sale_id_2}[0]
    ${discount_ratio}    get value from json     ${resp3.json()}     $..SalePromotions[?(@.PrereqQuantity==${prereq_quantity})].ProductDiscountRatio
    ${discount_ratio}    set variable     ${discount_ratio}[0]
    #Tính tiền
    ${tien_km}    evaluate     (${discount_ratio}*${gia_hh_mua})/100
    ${tien_truoc_km}    evaluate     ${gia_hh_mua}*${so_luong_hh}
    ${tien_hang}    evaluate     ${tien_truoc_km}-(${tien_km}*${so_luong_hh})-${discount_1}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Order":{"Extra":"{\\"Amount\\":${tien_hang},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"}}","OrderDetails":[{"OrderDetailId":0,"ProductCode":"${ma_hh_mua}","IsBatchExpireControl":false,"ProductId":${hh_mua_id},"IsMaster":true,"Discount":${tien_km},"Uuid":"f29${ui_id}f4e8","Price":${gia_hh_mua},"Quantity":${so_luong_hh}}],"UsingCod":1,"Uuid":"7e41${ui_id}2a8d77","Discount":${discount_1},"BranchId":${BRANCH_ID},"CustomerId":${cust_id},"SoldById":${sold_id},"OrderPromotions":[{"PromotionInfo":"${promotion_name_2}: Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_ratio}%","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":${hh_mua_id},"TargetType":1,"RelatedProductIds":"${hh_mua_id}","Type":8,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id},"PrintPromotionInfo":"Mua ${so_luong_hh} ${ten_hh_mua} giảm giá ${discount_ratio}%","AttachedProducts":[],"Discount":${tien_km},"RelatedCategoryIds":"","ProductQty":1},{"PromotionInfo":"${promotion_name_1}: Tổng tiền hàng từ 100,000 giảm 5,000 cho hoá đơn","SalePromotionId":${sale_id_2},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_2},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ 100,000 giảm 5,000 cho hoá đơn","InvoiceId":0,"Type":1,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":0,"TargetProductId":0,"TargetType":0,"Discount":${tien_km}}],"PriceBookId":0,"DeliveryDetail":{"Length":1,"Width":1,"Height":1,"SenderWardId":0,"Weight":500,"Type":0,"SenderAddress":"1","UseDefaultPartner":false,"Price":0,"Status":1,"DeliveryDetail":"[{\\"name\\":\\"${ten_hh_mua}\\",\\"quantity\\":${so_luong_hh}}]","Address":"","TotalPrice":${tien_truoc_km},"UsingPriceCod":1,"SenderMobile":"","OrderService":"","SenderLocationId":0,"Receiver":"","WardName":""},"Total":${tien_hang},"PaymingAmount":${tien_hang},"TotalPaymentInvoice":${tien_hang},"Payments":[{"Method":"Transfer","Id":-1,"Amount":${tien_hang}}],"Status":0,"FromFbPos":true,"SaleChannelId":${sale_ch_id},"TotalInvoice":${tien_hang}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn hàng mobile có giảm giá hóa đơn theo % hàng hóa 2 dòng
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh_1}    ${ma_hh_2}     ${so_luong_hh_2}    ${promotion_code_1}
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
    ${ten_hh_mua_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    #### data hàng hóa tặng
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_2}
    ${hh_2_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_mua_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_ratio}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['DiscountRatio']}
    #Tính tiền
    ${tien_hang_truoc_km}    evaluate     (${gia_hh_mua}*${so_luong_hh_1})+(${gia_hh_2}*${so_luong_hh_2})
    ${tien_km}     evaluate      (${discount_ratio}*${tien_hang_truoc_km})/100
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${tien_km}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     set variable     {"Order":{"CustomerId":${cust_id},"OrderDetails":[{"ProductCode":"${ma_hh_2}","Uuid":"beb80${ui_id}6e3169","Discount":0,"Price":${gia_hh_2},"ProductId":${hh_2_id},"IsBatchExpireControl":false,"IsMaster":true,"Quantity":${so_luong_hh_2},"OrderDetailId":0},{"ProductCode":"${ma_hh_mua}","IsMaster":true,"Uuid":"2e7b2a6${ui_id}14002b","OrderDetailId":0,"Price":${gia_hh_mua},"ProductId":${hh_mua_id},"Discount":0,"IsBatchExpireControl":false,"Quantity":${so_luong_hh_1}],"Extra":"{\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"},\\"PriceBookId\\":{\\"Name\\":\\"Bảng giá chung\\",\\"Id\\":0},\\"Amount\\":${tien_hang}}","PriceBookId":0,"Status":0,"Discount":${tien_km},"SoldById":${sold_id},"TotalInvoice":${tien_hang},"FromFbPos":true,"Total":${tien_hang},"BranchId":${BRANCH_ID},"DeliveryDetail":{"DeliveryDetail":"[{\\"name\\":\\"${ten_hh_mua_2}\\",\\"quantity\\":${so_luong_hh_1}},{\\"name\\":\\"${ten_hh_mua_1}\\",\\"quantity\\":${so_luong_hh_1}}]","Type":0,"Width":1,"Length":1,"OrderService":"","Height":1,"TotalPrice":${gia_hh_2},"Address":"","SenderAddress":"1","WardName":"","Weight":500,"SenderLocationId":0,"UsingPriceCod":1,"Status":1,"UseDefaultPartner":false,"Price":0,"Receiver":"","SenderMobile":"","SenderWardId":0},"UsingCod":1,"TotalPaymentInvoice":${tien_hang},"OrderPromotions":[{"PromotionInfo":"${promotion_name_1}: Tổng tiền hàng từ 130,000 giảm ${discount_ratio}% cho hoá đơn","SalePromotionId":${sale_id_1},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":5,"ProductId":0,"PromotionId":${promotion_id_1},"DiscountRatio":${discount_ratio},"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ 130,000 giảm ${discount_ratio}% cho hoá đơn","InvoiceId":0,"Type":1,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":0,"TargetProductId":0,"TargetType":0,"Discount":${tien_km}}],"SaleChannelId":${sale_ch_id},"PaymingAmount":${tien_hang},"Uuid":"d7d5${ui_id}0de63","Payments":[{"Amount":${tien_hang},"Id":-1,"Method":"Transfer"}]}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn đặt hàng mobile có KM đơn hàng theo hàng hóa % và KM mua hàng giảm giá hàng %
    [Documentation]    ${promotion_code_1} mã giảm giá mua hảng giảm giá hàng tính theo %, (mua hàng giảm giá theo nhóm hàng hóa)
    ...     ${promotion_code_2} mã giảm giá mua hàng giảm giá hàng theo số lượng mua - tính theo % (cả 2 KM đều thuộc KM hàng hóa)
    ...     ex:    mua 12 sản phẩm ${ma_hh_mua_1} áp dụng giảm giá ${promotion_code_1} 10% cho hàng hóa ${ma_hh_mua_2}    + KM giảm giá ${promotion_code_2} 2% cho hàng hóa 1 khi mua trên 5 sp ${ma_hh_mua_1}
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua_1}     ${so_luong_hh_1}    ${ma_hh_mua_2}     ${so_luong_hh_2}     ${promotion_code_1}     ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua_1}
    ${hh_mua_id_1}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_mua_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    #### data hàng hóa mua 2
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua_2}
    ${hh_mua_id_2}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_mua_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_ratio_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscountRatio']}
    # Lấy thông tin khuyến mại trong mã KM 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ###
    ${so_luong}    get value from json     ${resp3.json()}     $..Data..PrereqQuantity
    ${prereq_quantity}    set variable if     ${so_luong_hh_2}>${so_luong}[0] and ${so_luong_hh_2}<${so_luong[1]}     ${so_luong}[0]      ${so_luong}[1]
    ${sale_id_2}    get value from json     ${resp3.json()}     $..SalePromotions[?(@.PrereqQuantity==${prereq_quantity})].Id
    ${sale_id_2}    set variable    ${sale_id_2}[0]
    ${discount_ratio_2}    get value from json     ${resp3.json()}     $..SalePromotions[?(@.PrereqQuantity==${prereq_quantity})].ProductDiscountRatio
    ${discount_ratio_2}    set variable     ${discount_ratio_2}[0]
    #Tính tiền
    ${km_0}     evaluate     ${gia_hh_mua_1}*${discount_ratio_1}/100
    ${km_1}     evaluate     ${gia_hh_mua_1}*${discount_ratio_2}/100
    ${km_2}     evaluate     (${gia_hh_mua_2}*${discount_ratio_1})/100
    ${tien_km}    evaluate     (${km_1}*${so_luong_hh_1})+(${km_2}*${so_luong_hh_2})
    ${tien_hang_truoc_km}    evaluate     ${gia_hh_mua_1}*${so_luong_hh_1}+${gia_hh_mua_2}*${so_luong_hh_2}
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${tien_km}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Order":{"Total":${tien_hang},"Status":0,"PriceBookId":0,"UsingCod":1,"Extra":"{\\"Amount\\":${tien_hang},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"}}","TotalPaymentInvoice":${tien_hang},"SoldById":${sold_id},"Discount":0,"CustomerId":${cust_id},"TotalInvoice":${tien_hang},"OrderDetails":[{"Discount":${km_1},"Price":${gia_hh_mua_1},"IsBatchExpireControl":false,"ProductId":${hh_mua_id_1},"OrderDetailId":0,"IsMaster":true,"Uuid":"bc5${ui_id}ba1da","ProductCode":"${ma_hh_mua_1}","Quantity":${so_luong_hh_1}},{"Price":${gia_hh_mua_2},"OrderDetailId":0,"ProductId":${hh_mua_id_2},"Uuid":"48${ui_id}7a667b","Quantity":${so_luong_hh_2},"Discount":${km_2},"SalePromotionId":${promotion_id_1},"ProductCode":"${ma_hh_mua_2}","IsMaster":true,"IsBatchExpireControl":false}],"OrderPromotions":[{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh_1} ${ten_hh_mua_1} giảm giá ${discount_ratio_1}% cho ${so_luong_hh_2} ${ten_hh_mua_2}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id_1}","Type":5,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id_1},"PrintPromotionInfo":"Mua ${so_luong_hh_1} ${ten_hh_mua_1} giảm giá ${discount_ratio_1}% cho ${so_luong_hh_2} ${ten_hh_mua_2}","AttachedProducts":[],"Discount":${km_0},"RelatedCategoryIds":"","ProductQty":${so_luong_hh_1}},{"PromotionInfo":"${promotion_name_2}: Mua ${so_luong_hh_1} ${ten_hh_mua_1} giảm giá ${discount_ratio_2}%","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":${hh_mua_id_1},"TargetType":1,"RelatedProductIds":"${hh_mua_id_1}","Type":8,"DiscountRatio":0,"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id_1},"PrintPromotionInfo":"Mua ${so_luong_hh_1} ${ten_hh_mua_1} giảm giá ${discount_ratio_2}%","AttachedProducts":[],"Discount":${km_1},"RelatedCategoryIds":"","ProductQty":${so_luong_hh_2}}],"FromFbPos":true,"SaleChannelId":${sale_ch_id},"Payments":[{"Method":"Transfer","Id":-1,"Amount":${tien_hang}}],"Uuid":"21e${ui_id}3c964b","DeliveryDetail":{"Type":0,"DeliveryDetail":"[{\\"name\\":\\"${ten_hh_mua_1}\\",\\"quantity\\":${so_luong_hh_1}},{\\"name\\":\\"${ten_hh_mua_2}\\",\\"quantity\\":${so_luong_hh_2}}]","Status":1,"TotalPrice":${tien_hang},"Price":0,"Width":1,"SenderLocationId":0,"UsingPriceCod":1,"Weight":500,"Length":1,"Receiver":"","UseDefaultPartner":false,"SenderMobile":"0374656378","Address":"","Height":1,"SenderAddress":"1","WardName":"","SenderWardId":0,"OrderService":""},"PaymingAmount":${tien_hang},"BranchId":${BRANCH_ID}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn đặt hàng mobile có KM đơn hàng theo hàng hóa VNĐ và KM mua hàng giảm giá hàng VNĐ
    [Documentation]    ${promotion_code_1} mã giảm giá mua hảng giảm giá hàng tính theo VNĐ, (mua hàng giảm giá theo nhóm hàng hóa)
    ...     ${promotion_code_2} mã giảm giá mua hàng giảm giá hàng theo số lượng mua - tính theo VNĐ (cả 2 KM đều thuộc KM hàng hóa)
    ...     ex:    mua 12 sản phẩm ${ma_hh_mua_1} áp dụng giảm giá ${promotion_code_1} 10000 cho hàng hóa ${ma_hh_mua_2}    + KM giảm giá ${promotion_code_2} 10000 cho hàng hóa 1 khi mua trên 5 sp ${ma_hh_mua_1}
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua_1}     ${so_luong_hh_1}    ${ma_hh_mua_2}     ${so_luong_hh_2}     ${promotion_code_1}     ${promotion_code_2}
    ${sl_hh}     evaluate     ${so_luong_hh_1}+${so_luong_hh_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua_1}
    ${hh_mua_id_1}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_mua_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    #### data hàng hóa mua 2
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua_2}
    ${hh_mua_id_2}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_mua_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    # Lấy thông tin khuyến mại trong mã KM 1    - km mua hàng giảm giá theo số lượng mua
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    # Lấy thông tin khuyến mại trong mã KM 2 - KM mua hàng giảm giá hàng
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    #Tính tiền
    ${tien_hang}    evaluate     ((${gia_hh_mua_1}-${discount_1})*${so_luong_hh_1})+((${gia_hh_mua_2}-${discount_2})*${so_luong_hh_2})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Order":{"PriceBookId":0,"TotalPaymentInvoice":${tien_hang},"TotalInvoice":${tien_hang},"SoldById":${sold_id},"Payments":[{"Method":"Transfer","Amount":${tien_hang},"Id":-1}],"FromFbPos":true,"Extra":"{\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Amount\\":${tien_hang}}","UsingCod":1,"BranchId":${BRANCH_ID},"PaymingAmount":${tien_hang},"SaleChannelId":${sale_ch_id},"OrderDetails":[{"Discount":${discount_1},"Quantity":${so_luong_hh_1},"IsMaster":true,"ProductCode":"${ma_hh_mua_1}","Price":${gia_hh_mua_1},"ProductId":${hh_mua_id_1},"Uuid":"9909${ui_id}4ad5","IsBatchExpireControl":false,"OrderDetailId":0},{"OrderDetailId":0,"IsBatchExpireControl":false,"Quantity":${so_luong_hh_2},"ProductId":${hh_mua_id_2},"Price":${gia_hh_mua_2},"ProductCode":"${gia_hh_mua_2}","SalePromotionId":${promotion_id_2},"IsMaster":true,"Uuid":"6e01${ui_id}e98b","Discount":${discount_2}}],"Uuid":"e1${ui_id}b67","CustomerId":${cust_id},"DeliveryDetail":{"Length":1,"Width":1,"UseDefaultPartner":false,"OrderService":"","SenderLocationId":0,"SenderWardId":0,"TotalPrice":${tien_hang},"Type":0,"Receiver":"","UsingPriceCod":1,"Price":0,"SenderMobile":"","SenderAddress":"1","Height":1,"Status":1,"DeliveryDetail":"[{\\"name\\":\\"${ten_hh_mua_1}\\",\\"quantity\\":${so_luong_hh_1}},{\\"name\\":\\"${ten_hh_mua_2}\\",\\"quantity\\":${so_luong_hh_2}}]","Weight":500,"Address":""},"OrderPromotions":[{"PromotionInfo":"${promotion_name_2}: Mua ${so_luong_hh_1} ${ten_hh_mua_1} giảm giá ${discount_2} cho ${so_luong_hh_2} ${ten_hh_mua_2}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":0,"TargetType":1,"RelatedProductIds":"${hh_mua_id_1}","Type":5,"DiscountRatio":0,"PromotionId":${promotion_id_2},"SalePromotionId":${sale_id_2},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id_1},"PrintPromotionInfo":"Mua ${so_luong_hh_1} ${ten_hh_mua_1} giảm giá ${discount_2} cho ${so_luong_hh_2} ${ten_hh_mua_2}","AttachedProducts":[],"Discount":${discount_2},"RelatedCategoryIds":"","ProductQty":${so_luong_hh_1}},{"PromotionInfo":"${promotion_name_1}: Mua ${so_luong_hh_1} ${ten_hh_mua_1} giảm giá ${discount_1}","InvoiceValue":0,"PromotionApplicationType":"","RelatedProductQty":0,"ProductId":${hh_mua_id_1},"TargetType":1,"RelatedProductIds":"${hh_mua_id_1}","Type":8,"DiscountRatio":0,"PromotionId":${promotion_id_1},"SalePromotionId":${sale_id_1},"TargetProductId":0,"InvoiceId":0,"ProductPrice":0,"RelatedProductId":${hh_mua_id_1},"PrintPromotionInfo":"Mua ${so_luong_hh_1} ${ten_hh_mua_1} giảm giá ${discount_1}","AttachedProducts":[],"Discount":${discount_1},"RelatedCategoryIds":"","ProductQty":${sl_hh}}],"Status":0,"Total":${tien_hang},"Discount":0}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn hàng mobile áp dụng KM hóa đơn VNĐ với hàng hóa 2 dòng
    [Documentation]     ex: sử dụng KM hóa đơn "Tổng tiền hàng từ 100,000 giảm 5,000 cho hoá đơn"
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua_1}     ${so_luong_hh_1}    ${ma_hh_mua_2}     ${so_luong_hh_2}     ${promotion_code_1}
    ${sl_hh}     evaluate     ${so_luong_hh_1}+${so_luong_hh_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${sold_id}    get user id
    #### data hàng hóa mua 1
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua_1}
    ${hh_mua_id_1}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua_1}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_mua_1}       set variable     ${sp1_inf['Data'][0]['FullName']}
    #### data hàng hóa mua 2
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua_2}
    ${hh_mua_id_2}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua_2}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${ten_hh_mua_2}       set variable     ${sp1_inf['Data'][0]['FullName']}
    # Lấy thông tin khuyến mại trong mã KM 1    - km mua hàng giảm giá theo số lượng mua
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Discount']}
    # Lấy thông tin khuyến mại trong mã KM 2 - KM mua hàng giảm giá hàng
    #Tính tiền
    ${tien_hang_truoc_km}    evaluate     (${gia_hh_mua_1}*${so_luong_hh_1})+(${gia_hh_mua_2}*${so_luong_hh_2})
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${discount_1}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${data}     catenate     {"Order":{"DeliveryDetail":{"UseDefaultPartner":false,"DeliveryDetail":"[{\\"name\\":\\"${ten_hh_mua_1}\\",\\"quantity\\":${so_luong_hh_1}},{\\"name\\":\\"${ten_hh_mua_1}\\",\\"quantity\\":${so_luong_hh_2}}]","Length":1,"SenderAddress":"1","SenderLocationId":0,"SenderWardId":0,"ContactNumber":"","Status":1,"Width":1,"Address":"","OrderService":"","Receiver":"","Height":1,"WardName":"","Price":0,"Type":0,"TotalPrice":${tien_hang_truoc_km},"SenderMobile":"","Weight":500,"UsingPriceCod":1},"CustomerId":${cust_id},"FromFbPos":true,"SaleChannelId":${sale_ch_id},"Payments":[{"Id":-1,"Method":"Transfer","Amount":${tien_hang}}],"Uuid":"f1f${ui_id}409","BranchId":${BRANCH_ID},"Discount":${discount_1},"TotalInvoice":${tien_hang},"OrderDetails":[{"ProductCode":"${ma_hh_mua_1}","Discount":0,"Uuid":"ffb1${ui_id}cb7e","ProductId":${hh_mua_id_1},"Price":${gia_hh_mua_1},"OrderDetailId":0,"IsBatchExpireControl":false,"IsMaster":true,"Quantity":${so_luong_hh_1}},{"Uuid":"046${ui_id}ffc16","ProductId":${hh_mua_id_2},"ProductCode":"${ma_hh_mua_2}","Discount":0,"Quantity":${so_luong_hh_2},"IsMaster":true,"IsBatchExpireControl":false,"Price":${gia_hh_mua_2},"OrderDetailId":0}],"Status":0,"Extra":"{\\"Amount\\":${tien_hang},\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"}}","SoldById":${sold_id},"TotalPaymentInvoice":${tien_hang},"OrderPromotions":[{"PromotionInfo":"${promotion_name_1}: Tổng tiền hàng từ 100,000 giảm 5,000 cho hoá đơn","SalePromotionId":${sale_id_1},"PromotionApplicationType":"","RelatedCategoryIds":"","RelatedProductQty":0,"InvoiceValue":0,"ProductId":0,"PromotionId":${promotion_id_1},"DiscountRatio":0,"AttachedProducts":[],"PrintPromotionInfo":"Tổng tiền hàng từ 100,000 giảm 5,000 cho hoá đơn","InvoiceId":0,"Type":1,"ProductPrice":0,"RelatedProductId":-1,"ProductQty":0,"TargetProductId":0,"TargetType":0,"Discount":${discount_1}}],"UsingCod":1,"PaymingAmount":${tien_hang},"PriceBookId":0,"Total":${tien_hang}}}
    Log    ${data}
    Create Session    lolo1    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /orders?v=1&widgetVersion=v3   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn đặt hàng mobile áp dụng gộp 2 KM giảm tiền theo số lượng mua
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code_1}     ${promotion_code_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    # tt người dùng
#    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    get user id
    ## tt hàng hóa mua
    ${sp_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${product_id}    set variable      ${sp_inf['Data'][0]['ProductId']}
    ${product_code}    set variable      ${sp_inf['Filter']['ProductKey']}
    ${product_name}     set variable    ${sp_inf['Data'][0]['Name']}
    ${base_price}    set variable      ${sp_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_1}
    ${promotion_name_1}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_1}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_1}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_1}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    # Lấy thông tin khuyến mại trong mã KM 2
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code_2}
    ${promotion_name_2}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id_2}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id_2}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount_2}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    #Tính tiền
    ${discount}    evaluate    ${discount_1}+${discount_2}
    ${gia_sau_km}   evaluate    ${base_price}-${discount}
    ${amount}   evaluate    ${gia_sau_km}*${so_luong_hh}
    ###
    ${headers}  create dictionary    Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${body}    catenate    { "Order": { "BranchId": ${BRANCH_ID}, "CustomerId": ${cust_id}, "Discount": 0, "Extra": "{\\"PriceBookId\\":{\\"Name\\":\\"Bảng giá chung\\",\\"Id\\":0},\\"Amount\\":${amount},\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"}}", "FromFbPos": true, "OrderDetails": [ { "Discount": ${discount}, "IsBatchExpireControl": false, "IsMaster": true, "OrderDetailId": 0, "Price": ${base_price}, "ProductCode": "${product_code}", "ProductId": ${product_id}, "Quantity": ${so_luong_hh}, "Uuid": "" } ], "OrderPromotions": [ { "AttachedProducts": [], "Discount": ${discount_1}, "DiscountRatio": 0, "InvoiceId": 0, "InvoiceValue": 0, "PrintPromotionInfo": "Mua ${so_luong_hh} ${product_name} giảm giá ${discount_1}", "ProductId": ${product_id}, "ProductPrice": 0, "ProductQty": 1, "PromotionApplicationType": "", "PromotionId": ${promotion_id_1}, "PromotionInfo": "${promotion_name_1}: Mua ${so_luong_hh} ${product_name} giảm giá ${discount_1}", "RelatedCategoryIds": "", "RelatedProductId": ${product_id}, "RelatedProductIds": "${product_id}", "RelatedProductQty": 0, "SalePromotionId": ${sale_id_1}, "TargetProductId": 0, "TargetType": 1, "Type": 8 }, { "AttachedProducts": [], "Discount": ${discount_2}, "DiscountRatio": 0, "InvoiceId": 0, "InvoiceValue": 0, "PrintPromotionInfo": "Mua ${so_luong_hh} ${product_name} giảm giá ${discount_2}", "ProductId": ${product_id}, "ProductPrice": 0, "ProductQty": 2, "PromotionApplicationType": "", "PromotionId": ${promotion_id_2}, "PromotionInfo": "${promotion_name_2}: Mua ${so_luong_hh} ${product_name} giảm giá ${discount_2}", "RelatedCategoryIds": "", "RelatedProductId": ${product_id}, "RelatedProductIds": "${product_id}", "RelatedProductQty": 0, "SalePromotionId": ${sale_id_2}, "TargetProductId": 0, "TargetType": 1, "Type": 8 } ], "Payments": [ { "Amount": ${amount}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${amount}, "PriceBookId": 0, "SaleChannelId": ${sale_ch_id}, "SoldById": ${sold_id}, "Status": 0, "Total": ${amount}, "TotalInvoice": ${amount}, "TotalPaymentInvoice": ${amount}, "UsingCod": 0, "Uuid": "" } }
    log    ${body}
    create session    api    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    post request    api     /orders?v=1&widgetVersion=v3   data=${body}  headers=${headers}
    log    ${resp.text}
    should be equal as strings    ${resp.status_code}    200
    log to console    ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn đặt hàng mobile áp dụng KM giảm tiền theo số lượng mua - không gộp CTKM
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    # tt người dùng
#    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    get user id
    ## tt hàng hóa mua
    ${sp_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${product_id}    set variable      ${sp_inf['Data'][0]['ProductId']}
    ${product_code}    set variable      ${sp_inf['Filter']['ProductKey']}
    ${product_name}     set variable    ${sp_inf['Data'][0]['Name']}
    ${base_price}    set variable      ${sp_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${discount}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscount']}
    #Tính tiền
    ${gia_sau_km}   evaluate    ${base_price}-${discount}
    ${amount}   evaluate    ${gia_sau_km}*${so_luong_hh}
    ###
    ${headers}  create dictionary    Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${body}    catenate    { "Order": { "BranchId": ${BRANCH_ID}, "CustomerId": ${cust_id}, "Discount": 0, "Extra": "{\\"Amount\\":${amount},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"}}", "FromFbPos": true, "OrderDetails": [ { "Discount": ${discount}, "IsBatchExpireControl": false, "IsMaster": true, "OrderDetailId": 0, "Price": ${base_price}, "ProductCode": "${product_code}", "ProductId": ${product_id}, "Quantity": ${so_luong_hh}, "Uuid": "" } ], "OrderPromotions": [ { "AttachedProducts": [], "Discount": ${discount}, "DiscountRatio": 0, "InvoiceId": 0, "InvoiceValue": 0, "PrintPromotionInfo": "Mua ${so_luong_hh} ${product_name} giảm giá ${discount}", "ProductId": ${product_id}, "ProductPrice": 0, "ProductQty": 1, "PromotionApplicationType": "", "PromotionId": ${promotion_id}, "PromotionInfo": "${promotion_name}: Mua ${so_luong_hh} ${product_name} giảm giá ${discount}", "RelatedCategoryIds": "", "RelatedProductId": ${product_id}, "RelatedProductIds": "${product_id}", "RelatedProductQty": 0, "SalePromotionId": ${sale_id}, "TargetProductId": 0, "TargetType": 1, "Type": 8 } ], "Payments": [ { "Amount": ${amount}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${amount}, "PriceBookId": 0, "SaleChannelId": ${sale_ch_id}, "SoldById": ${sold_id}, "Status": 0, "Total": ${amount}, "TotalInvoice": ${amount}, "TotalPaymentInvoice": ${amount}, "UsingCod": 0, "Uuid": "" } }
    log    ${body}
    create session    api    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    post request    api     /orders?v=1&widgetVersion=v3   data=${body}  headers=${headers}
    log    ${resp.text}
    should be equal as strings    ${resp.status_code}    200
    log to console    ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn đặt hàng mobile áp dụng KM giảm % giá bán theo số lượng mua - không gộp CTKM
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    # tt người dùng
#    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    get user id
    ## tt hàng hóa mua
    ${sp_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${product_id}    set variable      ${sp_inf['Data'][0]['ProductId']}
    ${product_code}    set variable      ${sp_inf['Filter']['ProductKey']}
    ${product_name}     set variable    ${sp_inf['Data'][0]['Name']}
    ${base_price}    set variable      ${sp_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${%_discount}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscountRatio']}
    #Tính tiền
    ${discount}     evaluate    ${base_price}*${%_discount}/100
    ${gia_sau_km}   evaluate    ${base_price}-${discount}
    ${amount}   evaluate    ${gia_sau_km}*${so_luong_hh}
    ###
    ${headers}  create dictionary    Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${body}    catenate    { "Order": { "BranchId": ${BRANCH_ID}, "CustomerId": ${cust_id}, "Discount": 0, "Extra": "{\\"Amount\\":${amount},\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"}}", "FromFbPos": true, "OrderDetails": [ { "Discount": ${discount}, "IsBatchExpireControl": false, "IsMaster": true, "OrderDetailId": 0, "Price": ${base_price}, "ProductCode": "${product_code}", "ProductId": ${product_id}, "Quantity": ${so_luong_hh}, "Uuid": "" } ], "OrderPromotions": [ { "AttachedProducts": [], "Discount": ${discount}, "DiscountRatio": 0, "InvoiceId": 0, "InvoiceValue": 0, "PrintPromotionInfo": "Mua ${so_luong_hh} ${product_name} giảm giá ${%_discount}", "ProductId": ${product_id}, "ProductPrice": 0, "ProductQty": 1, "PromotionApplicationType": "", "PromotionId": ${promotion_id}, "PromotionInfo": "${promotion_name}: Mua ${so_luong_hh} ${product_name} giảm giá ${%_discount}", "RelatedCategoryIds": "", "RelatedProductId": ${product_id}, "RelatedProductIds": "${product_id}", "RelatedProductQty": 0, "SalePromotionId": ${sale_id}, "TargetProductId": 0, "TargetType": 1, "Type": 8 } ], "Payments": [ { "Amount": ${amount}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${amount}, "PriceBookId": 0, "SaleChannelId": ${sale_ch_id}, "SoldById": ${sold_id}, "Status": 0, "Total": ${amount}, "TotalInvoice": ${amount}, "TotalPaymentInvoice": ${amount}, "UsingCod": 0, "Uuid": "" } }
    log    ${body}
    create session    api    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    post request    api     /orders?v=1&widgetVersion=v3   data=${body}  headers=${headers}
    log    ${resp.text}
    should be equal as strings    ${resp.status_code}    200
    log to console    ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn đặt hàng mobile áp dụng giá bán khuyến mại theo số lượng mua - không gộp CTKM
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    # tt người dùng
#    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    get user id
    ## tt hàng hóa mua
    ${sp_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${product_id}    set variable      ${sp_inf['Data'][0]['ProductId']}
    ${product_code}    set variable      ${sp_inf['Filter']['ProductKey']}
    ${product_name}     set variable    ${sp_inf['Data'][0]['Name']}
    ${base_price}    set variable      ${sp_inf['Data'][0]['BasePrice']}
    # Lấy thông tin khuyến mại trong mã KM 1
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${promotion_code}
    ${promotion_name}     set variable     ${resp3.json()['Data'][0]['Name']}
    ${promotion_id}     set variable     ${resp3.json()['Data'][0]['Id']}
    ${sale_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${gia_sau_km}     set variable      ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductPrice']}
    ${discount}    evaluate    ${base_price}-${gia_sau_km}
    #Tính tiền
    ${amount}   evaluate    ${gia_sau_km}*${so_luong_hh}
    ###
    ${headers}  create dictionary    Authorization=${bearertoken}       Content-type=application/json   Retailer=${RETAILER_NAME}     App=iOS-fbpos-1.58.0
    ${body}    catenate    { "Order": { "BranchId": ${BRANCH_ID}, "CustomerId": ${cust_id}, "Discount": 0, "Extra": "{\\"PriceBookId\\":{\\"Name\\":\\"Bảng giá chung\\",\\"Id\\":0},\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"},\\"Amount\\":${amount}}", "FromFbPos": true, "OrderDetails": [ { "Discount": ${discount}, "IsBatchExpireControl": false, "IsMaster": true, "OrderDetailId": 0, "Price": ${base_price}, "ProductCode": "${product_code}", "ProductId": ${product_id}, "Quantity": ${so_luong_hh}, "Uuid": "" } ], "OrderPromotions": [ { "AttachedProducts": [], "Discount": ${discount}, "DiscountRatio": 0, "InvoiceId": 0, "InvoiceValue": 0, "PrintPromotionInfo": "Mua ${so_luong_hh} ${product_name} giá ${gia_sau_km}", "ProductId": ${product_id}, "ProductPrice": ${gia_sau_km}, "ProductQty": 1, "PromotionApplicationType": "", "PromotionId": ${promotion_id}, "PromotionInfo": "${promotion_name}: Mua ${so_luong_hh} ${product_name} giá ${gia_sau_km}", "RelatedCategoryIds": "", "RelatedProductId": ${product_id}, "RelatedProductIds": "${product_id}", "RelatedProductQty": 0, "SalePromotionId": ${sale_id}, "TargetProductId": 0, "TargetType": 1, "Type": 8 } ], "Payments": [ { "Amount": ${amount}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${amount}, "PriceBookId": 0, "SaleChannelId": ${sale_ch_id}, "SoldById": ${sold_id}, "Status": 0, "Total": ${amount}, "TotalInvoice": ${amount}, "TotalPaymentInvoice": ${amount}, "UsingCod": 0, "Uuid": "" } }
    log    ${body}
    create session    api    ${API_URL_MOBILE}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    post request    api     /orders?v=1&widgetVersion=v3   data=${body}  headers=${headers}
    log    ${resp.text}
    should be equal as strings    ${resp.status_code}    200
    log to console    ${resp.json()['Code']}
    [Return]     ${resp}

Tạo đơn hàng lodate trên mobile với nhiều lô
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
    ${hsd}    set variable     ${lodate1.json()['Data'][0]['Id']}
    ${amount}   evaluate     ${price}*${so_luong_lo_1}+${price}*${so_luong_lo_2}
    ${so_luong}    evaluate    ${so_luong_lo_1}+${so_luong_lo_2}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    ${body}    catenate    { "Order": { "BranchId": ${BranchId}, "CustomerId": ${cust_id} , "Discount": 0, "Extra": "{\\"Amount\\":${amount},\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"}}", "FromFbPos": true, "OrderDetails": [ { "Discount": 0, "IsBatchExpireControl": false, "IsMaster": true, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${product_code}", "ProductId": ${product_id}, "Quantity": ${so_luong}, "Uuid": "" } ], "OrderPromotions": [], "Payments": [ { "Amount": ${amount}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${amount}, "PriceBookId": 0, "SaleChannelId": ${sale_ch_id}, "SoldById": ${sold_id}, "Status": 0, "Total": ${amount}, "TotalInvoice": ${amount}, "TotalPaymentInvoice": ${amount}, "UsingCod": 0, "Uuid": "" } }
    log    ${body}
    Create Session    API     ${API_URL_MOBILE}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    /orders?v=1&widgetVersion=v3     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo đơn hàng trên mobile với nhiều hàng lodate
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_lodate_1}      ${ma_hh_lodate_2}     ${so_luong_lo_1}     ${so_luong_lo_2}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${page_id}      ${social_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    # tt người dùng
#    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    get user id
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_lodate_1}
    ${price_1}          set variable    ${sp1_inf['Data'][0]['BasePrice']}
    ${product_id_1}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${product_code_1}      set variable     ${sp1_inf['Data'][0]['Code']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_lodate_1}
    ${hsd_1}    set variable     ${lodate1.json()['Data'][0]['Id']}
    ${sp2_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_lodate_2}
    ${price_2}          set variable    ${sp2_inf['Data'][0]['BasePrice']}
    ${product_id_2}        set variable     ${sp2_inf['Data'][0]['Id']}
    ${product_code_2}      set variable     ${sp2_inf['Data'][0]['Code']}
    ${lodate2}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_lodate_2}
    ${hsd_2}    set variable     ${lodate1.json()['Data'][0]['Id']}
    ${amount}   evaluate     ${price_1}*${so_luong_lo_1}+${price_2}*${so_luong_lo_2}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    ${body}    catenate    { "Order": { "BranchId": ${BranchId}, "CustomerId": ${cust_id} , "Discount": 0, "Extra": "{\\"Amount\\":${amount},\\"PriceBookId\\":{\\"Name\\":\\"Bảng giá chung\\",\\"Id\\":0},\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"}}", "FromFbPos": true, "OrderDetails": [ { "Discount": 0, "IsBatchExpireControl": false, "IsMaster": true, "OrderDetailId": 0, "Price": ${price_1}, "ProductCode": "${product_code_1}", "ProductId": ${product_id_1}, "Quantity": ${so_luong_lo_1}, "Uuid": "" }, { "Discount": 0, "IsBatchExpireControl": false, "IsMaster": true, "OrderDetailId": 0, "Price": ${price_2}, "ProductCode": "${product_code_2}", "ProductId": ${product_id_2}, "Quantity": ${so_luong_lo_2}, "Uuid": "" } ], "OrderPromotions": [], "Payments": [ { "Amount": ${amount}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${amount}, "PriceBookId": 0, "SaleChannelId": ${sale_ch_id}, "SoldById": ${sold_id}, "Status": 0, "Total": ${amount}, "TotalInvoice": ${amount}, "TotalPaymentInvoice": ${amount}, "UsingCod": 0, "Uuid": "" } }
    log    ${body}
    Create Session    API     ${API_URL_MOBILE}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    /orders?v=1&widgetVersion=v3     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}