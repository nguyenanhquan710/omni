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


