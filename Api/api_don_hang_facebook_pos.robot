*** Settings ***
Resource          api_access.robot
Resource          Pos_Online/api_facebook_pos.robot
Resource          ../Common/Prepare/Hang_hoa/Sources/thietlap.robot
Resource          Facebook/api_chuong_trinh_khuyen_mai.robot
Resource          api_dathang.robot
*** Keywords ***
Lấy thông tin khách hàng FB theo SocialId
    [Arguments]    ${social_id}     ${page_id}
    ${path}     set variable    /customers/findbysocialid?SocialIds=${social_id},${social_id},${social_id}&SocialId=${social_id}&PageIdFacebook=${page_id}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    Create Session    lolo1    ${API_URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    ${path}    headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]     ${resp}

Tạo hóa đơn CTKM theo hàng hóa hình thức mua hàng giảm giá hàng cho sp lodate
    [Documentation]         Tạo CTKM "KM1" mua hàng lô A giảm giá 10 % hàng lô B (body của request là hàng hóa của 1 hàng A và 1 hàng B)
    ...     ${ma_ct_km}     = mã chương trình KM hoặc tên ct km
    [Arguments]    ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}     ${ma_hh_giam_gia}    ${so_luong_hh}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${social_id}     ${page_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ten_kh}    set variable     ${resp1.json()['Name']}
    ${ma_kh}     set variable    ${resp1.json()['Code']}
    ${sdt_kh}    set variable     ${resp1.json()['ContactNumber']}
    ${avatar}    set variable     ${resp1.json()}    $..Avatar
    ${avatar}    get value from json     ${resp1.json()}    $..Avatar
    ${conversation_id}    get regexp matches     ${avatar}[0]    psid.(\\d+)     1
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    set variable     ${resp2.json()['Id']}
    ${given_name}    set variable     ${resp2.json()['CompareGivenName']}
    ${phone}    set variable     ${resp2.json()['MobilePhone']}
    ## tt hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${unit_lodate}      set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_mua}
    ${hsd_hh1}    set variable     ${lodate1.json()['Data'][0]['Id']}
    # tt hàng hóa khuyến mại
    ${sp2_inf}    Lấy thông tin hàng hóa KV    ${ma_hh_giam_gia}
    ${ten_hh_giam_gia}    set variable     ${sp2_inf['Data'][0]['FullName']}
    ${hh_giam_gia_id}     set variable     ${sp2_inf['Data'][0]['Id']}
    ${gia_hh_giam_gia}      set variable     ${sp2_inf['Data'][0]['BasePrice']}
    ${lodate2}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_giam_gia}
    ${hsd_hh2}    set variable     ${lodate2.json()['Data'][0]['Id']}
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${ma_ct_km}
    ${percent}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['ProductDiscountRatio']}
    ${prereq_quantity}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['PrereqQuantity']}
    ${sale_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${promotion_id}    set variable    ${resp3.json()['Data'][0]['Id']}
    ${giam_gia}    evaluate     (${percent}*${gia_hh_giam_gia})/100
    ${giam_gia_tong}    evaluate     (${so_luong_hh}*${percent}*${gia_hh_giam_gia})/100
    ${tien_hang_truoc_km}    evaluate     (${gia_hh_mua}*${so_luong_hh}+${gia_hh_giam_gia}*${so_luong_hh})
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${giam_gia_tong}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable     {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${retailer_id},"CustomerId":${cust_id},"SoldById":${sold_id},"SoldBy":{"IdOld":0,"CompareGivenName":"${given_name}","CompareIsLimitedByTrans":false,"CompareIsShowSumRow":true,"CompareUserName":"Admin","IsTimeSheetException":false,"HasNoTimeSheetPermisstion":false,"IsRequestFromCpanel":false,"Id":${sold_id},"Email":"","GivenName":"${given_name}","MobilePhone":"${phone}","CreatedDate":"","IsActive":true,"IsAdmin":true,"RetailerId":${retailer_id},"UserName":"Admin","Type":0,"CreatedBy":0,"CanAccessAnySite":false,"LocationName":"","WardName":"","isDeleted":false,"Permissions":[],"Apps":[],"Invoices":[],"Transfers1":[],"PriceBookUsers":[],"CashFlows":[],"Invoices1":[],"Orders":[],"Returns1":[],"Manufacturings":[],"DamageItems":[],"TokenApis":[],"SmsEmailTemplates":[],"BalanceAdjustments1":[],"PointAdjustments":[],"PointAdjustmentsCreatedBy":[],"NotificationSettings":[],"DamageItems1":[],"PurchaseOrders1":[],"PurchaseReturns1":[],"CostAdjustments":[],"Devices":[],"OrderSuppliers":[],"OrderSuppliers1":[],"UserDevices":[],"PayslipPayments":[],"PayslipPaymentAllocations":[]},"SaleChannelId":${sale_ch_id},"OrderCode":"","Code":"Hóa đơn 1","Discount":0,"DiscountRatio":null,"InvoiceDetails":[{"BasePrice":${gia_hh_mua},"IsLotSerialControl":false,"IsBatchExpireControl":true,"IsRewardPoint":false,"Note":"","Price":${gia_hh_mua},"ProductId":${hh_mua_id},"Quantity":${so_luong_hh},"ProductCode":"${ma_hh_mua}","ProductName":"${ten_hh_mua}","Uuid":"1678${ui_id}8639","ProductBatchExpireId":${hsd_hh1},"Unit":"${unit_lodate}","SalePromotionId":null,"PriceByPromotion":null,"PromotionParentProductId":null},{"BasePrice":${gia_hh_giam_gia},"IsLotSerialControl":false,"IsBatchExpireControl":true,"IsRewardPoint":false,"Note":"","Price":${gia_hh_giam_gia},"ProductId":${hh_giam_gia_id},"Quantity":${so_luong_hh},"ProductCode":"${ma_hh_giam_gia}","Discount":${giam_gia},"DiscountRatio":${percent},"ProductName":"${ten_hh_giam_gia}","Uuid":"16${ui_id}98","ProductBatchExpireId":342196,"Unit":"${unit_lodate}","SalePromotionId":${sale_id},"PromotionParentProductId":${hh_mua_id}}],"InvoiceOrderSurcharges":[],"DeliveryDetail":{"PackageType":0,"Weight":500,"Length":1,"Width":1,"Height":1,"Price":0,"Type":0,"TypeName":"","Status":1,"UsingPriceCod":0,"UseDefaultPartner":false,"PartnerCode":null,"Receiver":"${ten_kh}","ContactNumber":"${sdt_kh}","LocationName":"","WardName":"","LastLocation":"","LastWard":"","CustomerId":${cust_id},"CustomerCode":"${ma_kh}","ExtraServicesData":{"ShipperNote":{},"PaymentBy":{}},"PartnerName":"","ExpectedDeliveryText":""},"UsingCod":1,"Payments":[{"Method":"Transfer","MethodStr":"Chuyển khoản","Amount":${tien_hang},"AccountId":0}],"Status":1,"Total":${tien_hang},"Surcharge":0,"Type":1,"Uuid":"1678${ui_id}8","addToAccount":"0","PayingAmount":${tien_hang},"Customer":{"Id":${cust_id},"Type":0,"Code":"${ma_kh}[0]","Name":"${ten_kh}","Gender":false,"ContactNumber":"${sdt_kh}","Email":"test@123.cv","RetailerId":${retailer_id},"Debt":100000,"ModifiedDate":"2023-03-13T16:50:24.8100000+07:00","CreatedDate":"2022-12-05T23:52:10.7670000+07:00","CreatedBy":${sold_id},"LocationName":"","Uuid":"1670${ui_id}9","IsActive":true,"BranchId":${BRANCH_ID},"Avatar":"https://platform-lookaside.fbsbx.com/platform/profilepic/?psid=4121865921197502&width=1024&ext=1672572358&hash=AeSyye7SlSaoTk7MpDg","WardName":"","LastTradingDate":"2023-03-13T16:50:24.1670000+07:00","isDeleted":false,"Revision":"AAAAADhEhOM=","SearchNumber":"${sdt_kh}","HashNumber":"040875651DECD4386371099D4A6953071FA36701","HashLastestNumber":"4271EE4F2AE2C78F581108F8F4BEE79993456484","CustomerGroupDetails":[],"CustomerSocials":[],"AddressBooks":[],"PaymentAllocation":[],"CustomerSupplierCombines":[],"IdOld":0,"CompareCode":"${ma_kh}","CompareName":"${ten_kh}","GenderName":"Nữ","MustUpdateDebt":false,"MustUpdatePoint":false,"InvoiceCount":0,"IsCusSupCombine":false,"ConfirmAdjustDebt":0,"ActiveMergeCusSup":false,"DisableReplicateKyc":false,"IsOptimizeUpdateKyc":false,"ConversationId":"${conversation_id}","CusDiscountGroups":[],"Groups":false},"TotalBeforeDiscount":${tien_hang_truoc_km},"ProductDiscount":${giam_gia_tong},"InvoicePromotions":[{"SalePromotionId":${sale_id},"Type":5,"TargetType":1,"TargetProductId":${hh_mua_id},"PromotionId":${promotion_id},"ProductId":${hh_giam_gia_id},"RelatedProductId":${hh_mua_id},"DiscountRatio":${percent},"RelatedProductQty":${prereq_quantity},"ProductQty":${prereq_quantity},"CartItemUuid":"167${ui_id}639","ProductIds":"${hh_giam_gia_id}","RelatedProductIds":"${hh_mua_id}","RelatedCategoryIds":""}],"InvoiceWarranties":[],"Id":null,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn lodate với CTKM nhiều dòng giảm giá hàng khi mua hàng lô khác
    [Documentation]        1. Gian hàng bật áp dụng tự động KM , bật áp dụng gộp
    ...                    2. Tạo hóa đơn với  hàng A dòng 1 giá bán = 150k            3. Thêm dòng cho hàng A giá bán dòng 2 = 100k
    ...                    CTKM:               hóa đơn từ 100k giảm giá 10% 1 hàng lô B       hóa đơn từ 200k giảm giá 20% 2 hàng lô B
    ...     ${ma_ct_km}     = mã chương trình KM hoặc tên ct km
    [Arguments]    ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}     ${ma_hh_giam_gia}    ${so_luong_hh}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${social_id}     ${page_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ten_kh}    set variable     ${resp1.json()['Name']}
    ${ma_kh}     set variable    ${resp1.json()['Code']}
    ${sdt_kh}    set variable     ${resp1.json()['ContactNumber']}
    ${avatar}    get value from json     ${resp1.json()}    $..Avatar
    ${conversation_id}    get regexp matches     ${avatar}[0]    psid.(\\d+)     1
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    set variable     ${resp2.json()['Id']}
    ${given_name}    set variable     ${resp2.json()['CompareGivenName']}
    ${phone}    set variable     ${resp2.json()['MobilePhone']}
    ## tt hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${unit_lodate}      set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_mua}
    ${hsd_hh1}    set variable     ${lodate1.json()['Data'][0]['Id']}
    # tt hàng hóa khuyến mại
    ${sp2_inf}    Lấy thông tin hàng hóa KV    ${ma_hh_giam_gia}
    ${ten_hh_giam_gia}    set variable     ${sp2_inf['Data'][0]['FullName']}
    ${hh_giam_gia_id}     set variable     ${sp2_inf['Data'][0]['Id']}
    ${gia_hh_giam_gia}      set variable     ${sp2_inf['Data'][0]['BasePrice']}
    ${lodate2}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_giam_gia}
    ${hsd_hh2}    set variable     ${lodate2.json()['Data'][0]['Id']}
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${ma_ct_km}
    ${percent}    get value from json    ${resp3.json()}     $..SalePromotions[?(@.ReceivedQuantity==${so_luong_hh})].ProductDiscountRatio
    ${percent}    set variable if    ${percent}      ${percent}[0]    0
    ${sale_id}    Get Value From Json    ${resp3.json()}     $..SalePromotions[?(@.ReceivedQuantity==${so_luong_hh})].Id
    ${promotion_id}    set variable    ${resp3.json()['Data'][0]['Id']}
    ${giam_gia}    evaluate     (${percent}*${gia_hh_giam_gia})/100
    ${giam_gia_tong}    evaluate     (${so_luong_hh}*${percent}*${gia_hh_giam_gia})/100
    ${tien_hang_truoc_km}    evaluate     (${gia_hh_mua}*${so_luong_hh}+${gia_hh_giam_gia}*${so_luong_hh})
    ${tien_hang}    evaluate     ${tien_hang_truoc_km}-${giam_gia_tong}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable     {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${retailer_id},"CustomerId":${cust_id},"SoldById":${sold_id},"SoldBy":{"IdOld":0,"CompareGivenName":"${given_name}","CompareIsLimitedByTrans":false,"CompareIsShowSumRow":true,"CompareUserName":"Admin","IsTimeSheetException":false,"HasNoTimeSheetPermisstion":false,"IsRequestFromCpanel":false,"Id":${sold_id},"Email":"","GivenName":"${given_name}","MobilePhone":"{phone}","CreatedDate":"","IsActive":true,"IsAdmin":true,"RetailerId":${retailer_id},"UserName":"Admin","Type":0,"CreatedBy":0,"CanAccessAnySite":false,"LocationName":"","WardName":"","isDeleted":false,"Permissions":[],"Apps":[],"Invoices":[],"Transfers1":[],"PriceBookUsers":[],"CashFlows":[],"Invoices1":[],"Orders":[],"Returns1":[],"Manufacturings":[],"DamageItems":[],"TokenApis":[],"SmsEmailTemplates":[],"BalanceAdjustments1":[],"PointAdjustments":[],"PointAdjustmentsCreatedBy":[],"NotificationSettings":[],"DamageItems1":[],"PurchaseOrders1":[],"PurchaseReturns1":[],"CostAdjustments":[],"Devices":[],"OrderSuppliers":[],"OrderSuppliers1":[],"UserDevices":[],"PayslipPayments":[],"PayslipPaymentAllocations":[]},"SaleChannelId":${sale_ch_id},"OrderCode":"","Code":"Hóa đơn 1","Discount":0,"DiscountRatio":null,"InvoiceDetails":[{"BasePrice":${gia_hh_mua},"IsLotSerialControl":false,"IsBatchExpireControl":true,"IsRewardPoint":false,"Note":"","Price":${gia_hh_mua},"ProductId":${hh_mua_id},"Quantity":1,"ProductCode":"${ma_hh_mua}","ProductName":"${ten_hh_mua}","Uuid":"${ui_id}","ProductBatchExpireId":${hsd_hh1},"Unit":"${unit_lodate}","SalePromotionId":null,"PriceByPromotion":null,"PromotionParentProductId":null},{"BasePrice":${gia_hh_mua},"IsLotSerialControl":false,"IsBatchExpireControl":true,"IsRewardPoint":false,"Note":"","Price":${gia_hh_mua},"ProductId":${hh_mua_id},"Quantity":1,"ProductCode":"${ma_hh_mua}","ProductName":"${ten_hh_mua}","Uuid":"16${ui_id}97","ProductBatchExpireId":${hsd_hh1},"Unit":"${unit_lodate}","SalePromotionId":null,"PriceByPromotion":null,"PromotionParentProductId":null},{"BasePrice":${gia_hh_giam_gia},"IsLotSerialControl":false,"IsBatchExpireControl":true,"IsRewardPoint":false,"Note":"","Price":${gia_hh_giam_gia},"ProductId":${hh_giam_gia_id},"Quantity":${so_luong_hh},"ProductCode":"${ma_hh_giam_gia}","Discount":${giam_gia},"DiscountRatio":${percent},"ProductName":"${ten_hh_giam_gia}","Uuid":"${ui_id}47","ProductBatchExpireId":${hsd_hh2},"Unit":"${unit_lodate}","SalePromotionId":${sale_id}[0]}],"InvoiceOrderSurcharges":[],"DeliveryDetail":{"PackageType":0,"Weight":500,"Length":1,"Width":1,"Height":1,"Price":0,"Type":0,"TypeName":"","Status":1,"UsingPriceCod":0,"UseDefaultPartner":false,"PartnerCode":null,"Receiver":"${ten_kh}","ContactNumber":"${sdt_kh}","LocationName":"","WardName":"","LastLocation":"","LastWard":"","CustomerId":${cust_id},"CustomerCode":"${ma_kh}","ExtraServicesData":{"ShipperNote":{},"PaymentBy":{}},"PartnerName":"","ExpectedDeliveryText":""},"UsingCod":1,"Payments":[{"Method":"Transfer","MethodStr":"Chuyển khoản","Amount":${tien_hang},"AccountId":0}],"Status":1,"Total":${tien_hang},"Surcharge":0,"Type":1,"Uuid":"${ui_id}","addToAccount":"0","PayingAmount":${tien_hang},"Customer":{"Id":${cust_id},"Type":0,"Code":"${ma_kh}","Name":"${ten_kh}","Gender":false,"ContactNumber":"${sdt_kh}","Email":"","RetailerId":${retailer_id},"Debt":${gia_hh_giam_gia},"ModifiedDate":"2023-03-14T10:29:20.1600000+07:00","CreatedDate":"2022-12-05T23:52:10.7670000+07:00","CreatedBy":${sold_id},"LocationName":"","Uuid":"${ui_id}","IsActive":true,"BranchId":${BRANCH_ID},"Avatar":"${avatar}","WardName":"","LastTradingDate":"2023-03-14T10:29:19.7030000+07:00","isDeleted":false,"Revision":"AAAAADhd/rc=","SearchNumber":"${sdt_kh}","HashNumber":"040875651DECD4386371099D4A6953071FA36701","HashLastestNumber":"4271EE4F2AE2C78F581108F8F4BEE79993456484","CustomerGroupDetails":[],"CustomerSocials":[],"AddressBooks":[],"PaymentAllocation":[],"CustomerSupplierCombines":[],"IdOld":0,"CompareCode":"${ma_kh}","CompareName":"${ten_kh}","GenderName":"","MustUpdateDebt":false,"MustUpdatePoint":false,"InvoiceCount":0,"IsCusSupCombine":false,"ConfirmAdjustDebt":0,"ActiveMergeCusSup":false,"DisableReplicateKyc":false,"IsOptimizeUpdateKyc":false,"ConversationId":"${conversation_id}"},"TotalBeforeDiscount":${tien_hang_truoc_km},"ProductDiscount":${giam_gia},"InvoicePromotions":[{"Type":3,"TargetType":0,"SalePromotionId":${sale_id}[0],"PromotionId":${promotion_id},"ProductId":${hh_giam_gia_id},"ProductQty":${so_luong_hh},"PromotionInfo":"","PrintPromotionInfo":"","ProductIds":"${hh_giam_gia_id}"}],"InvoiceWarranties":[],"Id":null,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn lodate mua hàng tặng hàng lodate
    [Documentation]        Mua hàng 2 dòng, có đơn hàng gía trị 300k -> khuyến mại tặng 1 hàng lodate A, mua hàng có đơn giá > 400k tặng 2 hàng loadte B
    [Arguments]    ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}     ${ma_hh_giam_gia}    ${so_luong_hh}    ${so_luong_dc_tang}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${social_id}     ${page_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ten_kh}    set variable     ${resp1.json()['Name']}
    ${ma_kh}     set variable    ${resp1.json()['Code']}
    ${sdt_kh}    set variable     ${resp1.json()['ContactNumber']}
    ${avatar}    get value from json     ${resp1.json()}    $..Avatar
    ${conversation_id}    get regexp matches     ${avatar}[0]    psid.(\\d+)     1
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    set variable     ${resp2.json()['Id']}
    ${given_name}    set variable     ${resp2.json()['CompareGivenName']}
    ${phone}    set variable     ${resp2.json()['MobilePhone']}
    ## tt hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${unit_lodate}      set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_mua}
    ${hsd_hh1}    set variable     ${lodate1.json()['Data'][0]['Id']}
    # tt hàng hóa khuyến mại
    ${sp2_inf}    Lấy thông tin hàng hóa KV    ${ma_hh_giam_gia}
    ${ten_hh_giam_gia}    set variable     ${sp2_inf['Data'][0]['FullName']}
    ${hh_giam_gia_id}     set variable     ${sp2_inf['Data'][0]['Id']}
    ${gia_hh_giam_gia}      set variable     ${sp2_inf['Data'][0]['BasePrice']}
    ${lodate2}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_giam_gia}
    ${hsd_hh2}    set variable     ${lodate2.json()['Data'][0]['Id']}
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${ma_ct_km}
    ${sale_id}    Get Value From Json    ${resp3.json()}     $..SalePromotions[?(@.ReceivedQuantity==${so_luong_dc_tang})].Id
    ${promotion_id}    set variable    ${resp3.json()['Data'][0]['Id']}
    ${giam_gia}    evaluate     ${gia_hh_giam_gia}*${so_luong_dc_tang}
    ${tien_hang_truoc_km}    evaluate     (${gia_hh_mua}*${so_luong_hh}+${gia_hh_giam_gia}*${so_luong_dc_tang})
    ${tien_hang}    evaluate    (${gia_hh_mua}*${so_luong_hh})
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable     {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${retailer_id},"CustomerId":${cust_id},"SoldById":${sold_id},"SoldBy":{"IdOld":0,"CompareGivenName":"${given_name}","CompareIsLimitedByTrans":false,"CompareIsShowSumRow":true,"CompareUserName":"Admin","IsTimeSheetException":false,"HasNoTimeSheetPermisstion":false,"IsRequestFromCpanel":false,"Id":${sold_id},"Email":"","GivenName":"${given_name}","MobilePhone":"${phone}","CreatedDate":"","IsActive":true,"IsAdmin":true,"RetailerId":${retailer_id},"UserName":"Admin","Type":0,"CreatedBy":0,"CanAccessAnySite":false,"LocationName":"","WardName":"","isDeleted":false,"Permissions":[],"Apps":[],"Invoices":[],"Transfers1":[],"PriceBookUsers":[],"CashFlows":[],"Invoices1":[],"Orders":[],"Returns1":[],"Manufacturings":[],"DamageItems":[],"TokenApis":[],"SmsEmailTemplates":[],"BalanceAdjustments1":[],"PointAdjustments":[],"PointAdjustmentsCreatedBy":[],"NotificationSettings":[],"DamageItems1":[],"PurchaseOrders1":[],"PurchaseReturns1":[],"CostAdjustments":[],"Devices":[],"OrderSuppliers":[],"OrderSuppliers1":[],"UserDevices":[],"PayslipPayments":[],"PayslipPaymentAllocations":[]},"SaleChannelId":${sale_ch_id},"OrderCode":"","Code":"Hóa đơn 1","Discount":0,"DiscountRatio":null,"InvoiceDetails":[{"BasePrice":${gia_hh_mua},"IsLotSerialControl":false,"IsBatchExpireControl":true,"IsRewardPoint":false,"Note":"","Price":${gia_hh_mua},"ProductId":${hh_mua_id},"Quantity":${so_luong_hh},"ProductCode":"${ma_hh_mua}","ProductName":"${ten_hh_mua}","Uuid":"${ui_id}","ProductBatchExpireId":${hsd_hh1},"Unit":"${unit_lodate}","SalePromotionId":null,"PriceByPromotion":null,"PromotionParentProductId":null},{"BasePrice":${gia_hh_giam_gia},"IsLotSerialControl":false,"IsBatchExpireControl":true,"IsRewardPoint":false,"Note":"","Price":${gia_hh_giam_gia},"ProductId":${hh_giam_gia_id},"Quantity":2,"ProductCode":"${ma_hh_giam_gia}","Discount":${gia_hh_giam_gia},"ProductName":"${ten_hh_giam_gia}","OriginPrice":${gia_hh_giam_gia},"Uuid":"1678${ui_id}4","ProductBatchExpireId":${hsd_hh2},"Unit":"${unit_lodate}","SalePromotionId":${sale_id}}],"InvoiceOrderSurcharges":[],"DeliveryDetail":{"PackageType":0,"Weight":500,"Length":1,"Width":1,"Height":1,"Price":0,"Type":0,"TypeName":"","Status":1,"UsingPriceCod":0,"UseDefaultPartner":false,"PartnerCode":null,"Receiver":"${ten_kh}","ContactNumber":"${sdt_kh}","LocationName":"","WardName":"","LastLocation":"","LastWard":"","CustomerId":${cust_id},"CustomerCode":"${ma_kh}","ExtraServicesData":{"ShipperNote":{},"PaymentBy":{}},"PartnerName":"","ExpectedDeliveryText":""},"UsingCod":1,"Payments":[{"Method":"Transfer","MethodStr":"Chuyển khoản","Amount":${tien_hang},"AccountId":0}],"Status":1,"Total":${tien_hang},"Surcharge":0,"Type":1,"Uuid":"167${ui_id}021","addToAccount":"0","PayingAmount":${tien_hang},"Customer":{"Id":${cust_id},"Type":0,"Code":"${ma_kh}","Name":"${ten_kh}","Gender":false,"ContactNumber":"${sdt_kh}","Email":"","RetailerId":${retailer_id},"Debt":100000,"ModifiedDate":"2023-03-15T14:13:03.0170000+07:00","CreatedDate":"2022-12-05T23:52:10.7670000+07:00","CreatedBy":${sold_id},"LocationName":"","Uuid":"1670${ui_id}169","IsActive":true,"BranchId":${BRANCH_ID},"Avatar":"${avatar}","WardName":"","LastTradingDate":"2023-03-15T14:13:02.6600000+07:00","isDeleted":false,"Revision":"AAAAADiJHDM=","SearchNumber":"${sdt_kh}","HashNumber":"040875651DECD4386371099D4A6953071FA36701","HashLastestNumber":"4271EE4F2AE2C78F581108F8F4BEE79993456484","CustomerGroupDetails":[],"CustomerSocials":[],"AddressBooks":[],"PaymentAllocation":[],"CustomerSupplierCombines":[],"IdOld":0,"CompareCode":"${ma_kh}","CompareName":"${ten_kh}","GenderName":"Nữ","MustUpdateDebt":false,"MustUpdatePoint":false,"InvoiceCount":0,"IsCusSupCombine":false,"ConfirmAdjustDebt":0,"ActiveMergeCusSup":false,"DisableReplicateKyc":false,"IsOptimizeUpdateKyc":false,"ConversationId":"${conversation_id}","CusDiscountGroups":[],"Groups":false},"TotalBeforeDiscount":${tien_hang_truoc_km},"ProductDiscount":${giam_gia},"InvoicePromotions":[{"Type":2,"TargetType":0,"SalePromotionId":${sale_id},"PromotionId":${promotion_id},"ProductId":${hh_giam_gia_id},"ProductQty":${so_luong_dc_tang},"ProductIds":"${hh_giam_gia_id}"}],"InvoiceWarranties":[],"Id":null,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Tạo hóa đơn theo CTKM giảm giá theo số lượng mua Khàng lodate
    [Arguments]    ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}      ${so_luong_hh}
    ${retailer_id}    get retailerid
    ${sale_ch_id}     Get Sale Channel Id    Facebook
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${social_id}     ${page_id}
    ${cust_id}   set variable     ${resp1.json()['Id']}
    ${ten_kh}    set variable     ${resp1.json()['Name']}
    ${ma_kh}     set variable    ${resp1.json()['Code']}
    ${sdt_kh}    set variable     ${resp1.json()['ContactNumber']}
    ${avatar}    get value from json     ${resp1.json()}    $..Avatar
    ${conversation_id}    get regexp matches     ${avatar}[0]    psid.(\\d+)     1
    ${ui_id}    generate random string     12    [NUMBERS]
    # tt người dùng
    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    set variable     ${resp2.json()['Id']}
    ${given_name}    set variable     ${resp2.json()['CompareGivenName']}
    ${phone}    set variable     ${resp2.json()['MobilePhone']}
    ## tt hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${unit_lodate}      set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_mua}
    ${hsd_hh1}    set variable     ${lodate1.json()['Data'][0]['Id']}
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${ma_ct_km}
    ${sale_id}    Get Value From Json    ${resp3.json()}     $..SalePromotions[?(@.PrereqQuantity==${so_luong_hh})].Id
    ${sale_id}     set variable if    ${sale_id}     ${sale_id}[0]     0
    ${percent}    get value from json    ${resp3.json()}     $..SalePromotions[?(@.PrereqQuantity==${so_luong_hh})].ProductDiscountRatio
    ${percent}     set variable if    ${percent}      ${percent}[0]     0
    ${promotion_id}    set variable    ${resp3.json()['Data'][0]['Id']}
    ${giam_gia}    evaluate    ( ${gia_hh_mua}*${percent})/100
    ${tien_hang_truoc_km}    evaluate     (${gia_hh_mua}*${so_luong_hh})
    ${tien_duoc_giam_gia}    evaluate    ${gia_hh_mua}-${giam_gia}
    ${tien_hang}    evaluate    ${tien_duoc_giam_gia}*${so_luong_hh}
    ###
    ${headers}    Create Dictionary     Authorization=${bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable     {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${retailer_id},"CustomerId":${cust_id},"SoldById":${sold_id},"SoldBy":{"IdOld":0,"CompareGivenName":"${given_name}","CompareIsLimitedByTrans":false,"CompareIsShowSumRow":true,"CompareUserName":"Admin","IsTimeSheetException":false,"HasNoTimeSheetPermisstion":false,"IsRequestFromCpanel":false,"Id":${sold_id},"Email":"","GivenName":"${given_name}","MobilePhone":"${phone}","CreatedDate":"","IsActive":true,"IsAdmin":true,"RetailerId":${retailer_id},"UserName":"Admin","Type":0,"CreatedBy":0,"CanAccessAnySite":false,"LocationName":"","WardName":"","isDeleted":false,"Permissions":[],"Apps":[],"Invoices":[],"Transfers1":[],"PriceBookUsers":[],"CashFlows":[],"Invoices1":[],"Orders":[],"Returns1":[],"Manufacturings":[],"DamageItems":[],"TokenApis":[],"SmsEmailTemplates":[],"BalanceAdjustments1":[],"PointAdjustments":[],"PointAdjustmentsCreatedBy":[],"NotificationSettings":[],"DamageItems1":[],"PurchaseOrders1":[],"PurchaseReturns1":[],"CostAdjustments":[],"Devices":[],"OrderSuppliers":[],"OrderSuppliers1":[],"UserDevices":[],"PayslipPayments":[],"PayslipPaymentAllocations":[]},"SaleChannelId":${sale_ch_id},"OrderCode":"","Code":"Hóa đơn 1","Discount":0,"DiscountRatio":null,"InvoiceDetails":[{"BasePrice":${gia_hh_mua},"IsLotSerialControl":false,"IsBatchExpireControl":true,"IsRewardPoint":false,"Note":"","Price":${gia_hh_mua},"ProductId":${hh_mua_id},"Quantity":${so_luong_hh},"ProductCode":"${ma_hh_mua}","Discount":${giam_gia},"DiscountRatio":${percent},"ProductName":"${ten_hh_mua}","Uuid":"${ui_id}","ProductBatchExpireId":${hsd_hh1},"Unit":"${unit_lodate}","SalePromotionId":${sale_id},"PriceByPromotion":${tien_duoc_giam_gia},"PromotionParentProductId":${hh_mua_id}}],"InvoiceOrderSurcharges":[],"DeliveryDetail":{"PackageType":0,"Weight":500,"Length":1,"Width":1,"Height":1,"Price":0,"Type":0,"TypeName":"","Status":1,"UsingPriceCod":0,"UseDefaultPartner":false,"PartnerCode":null,"Receiver":"${ten_kh}","ContactNumber":"${sdt_kh}","LocationName":"","WardName":"","LastLocation":"","LastWard":"","CustomerId":${cust_id},"CustomerCode":"${ma_kh}","ExtraServicesData":{"ShipperNote":{},"PaymentBy":{}},"PartnerName":"","ExpectedDeliveryText":""},"UsingCod":1,"Payments":[{"Method":"Transfer","MethodStr":"Chuyển khoản","Amount":${tien_hang},"AccountId":0}],"Status":1,"Total":${tien_hang},"Surcharge":0,"Type":1,"Uuid":"167${ui_id}417","addToAccount":"0","PayingAmount":${tien_hang},"Customer":{"Id":${cust_id},"Type":0,"Code":"${ma_kh}","Name":"${ten_kh}","Gender":false,"ContactNumber":"${sdt_kh}","Email":"test@123.cv","RetailerId":${retailer_id},"Debt":100000,"ModifiedDate":"2023-03-16T15:03:05.5770000+07:00","CreatedDate":"2022-12-05T23:52:10.7670000+07:00","CreatedBy":${sold_id},"LocationName":"","Uuid":"1670${ui_id}","IsActive":true,"BranchId":${BRANCH_ID},"Avatar":"https://platform-lookaside.fbsbx.com/platform/profilepic/?psid=4121865921197502&width=1024&ext=1672572358&hash=AeSyye7SlSaoTk7MpDg","WardName":"","LastTradingDate":"2023-03-16T15:03:05.1600000+07:00","isDeleted":false,"Revision":"AAAAADiyi3Y=","SearchNumber":"${sdt_kh}","HashNumber":"040875651DECD4386371099D4A6953071FA36701","HashLastestNumber":"4271EE4F2AE2C78F581108F8F4BEE79993456484","CustomerGroupDetails":[],"CustomerSocials":[],"AddressBooks":[],"PaymentAllocation":[],"CustomerSupplierCombines":[],"IdOld":0,"CompareCode":"${ma_kh}","CompareName":"${ten_kh}","GenderName":"Nữ","MustUpdateDebt":false,"MustUpdatePoint":false,"InvoiceCount":0,"IsCusSupCombine":false,"ConfirmAdjustDebt":0,"ActiveMergeCusSup":false,"DisableReplicateKyc":false,"IsOptimizeUpdateKyc":false,"ConversationId":"${conversation_id}","CusDiscountGroups":[],"Groups":false},"TotalBeforeDiscount":${tien_hang_truoc_km},"ProductDiscount":${tien_duoc_giam_gia},"InvoicePromotions":[{"Type":8,"TargetType":1,"SalePromotionId":${sale_id},"PromotionId":${promotion_id},"ProductId":${hh_mua_id},"ProductPrice":20,"ProductQty":${so_luong_hh},"RelatedProductId":${hh_mua_id},"CartItemUuid":"${ui_id}","RelatedProductIds":"${hh_mua_id}","RelatedCategoryIds":"","PromotionApplicationType":"%"}],"InvoiceWarranties":[],"Id":null,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    log to console     ${resp.json()['Code']}
    [Return]     ${resp}

Get Sale Channel Id
    [Arguments]    ${ten_kenh_ban}
    ${headers}    Create Dictionary      Authorization=${bearertoken}     branchid=${BRANCH_ID}    Content-type=application/json     retailer=${RETAILER_NAME}
    Create Session    lolo1     ${URL}   headers=${headers}    verify=True      timeout=${timeout}     max_retries=${max_retries}
    ${response}     Get Request    lolo1      /api/salechannel
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${Sale_channel_id}    Get Data From Response Json      ${response.json()}     $..Data[?(@.Name=='${ten_kenh_ban}')].Id
    [Return]    ${Sale_channel_id}

Tạo đơn đặt hàng lodate
    [Arguments]     ${ten_kenh_ban}    ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json     retailer=${RETAILER_NAME}
    ${data}     set variable    {"Order":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"SaleChannelId": ${Sale_channel_id},"OrderDetails":[{"BasePrice":340000,"IsRewardPoint":true,"Note":"","Price":340000,"ProductId":${product_id},"ProductBatchExpireId": null,"Quantity":${so_luong_ban}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":340000,"AccountId":0}],"Status":1,"Total":340000,"addToAccount":"0","PayingAmount":340000,"TotalBeforeDiscount":340000,"FromFbPos":true}}
    Log    ${data}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/orders   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    ${ma_dh_fbpos}     Get Data From Response Json    ${resp.json()}      $.Code
    [Return]     ${ma_dh_fbpos}

Tạo hóa đơn lodate
    [Arguments]     ${ten_kenh_ban}    ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${get_id_lo}    Get id lo tab Lo - HSD frm API     ${product_code}   ${input_tenlo}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"SaleChannelId": ${Sale_channel_id},"InvoiceDetails":[{"BasePrice":100000,"Price":100000,"ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    ${ma_hd_fbpos}     Get Data From Response Json    ${resp.json()}      $.Code
    [Return]     ${ma_hd_fbpos}

Tạo hóa đơn lodate có nhiều dòng
    [Arguments]     ${ten_kenh_ban}    ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${get_id_lo}    Get id lo tab Lo - HSD frm API     ${product_code}   ${input_tenlo}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"SaleChannelId": ${Sale_channel_id},"InvoiceDetails":[{"BasePrice":100000,"Price":100000,"Note":"ghi chú dòng 1","ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}},{"BasePrice":50000,"Price":50000,"Note":"ghi chú dòng 2","ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    ${ma_hd_fbpos}     Get Data From Response Json    ${resp.json()}      $.Code
    [Return]     ${ma_hd_fbpos}

Tạo hóa đơn lodate với số lượng bán > số lượng lô tồn trên facebook pos
    [Arguments]     ${ten_kenh_ban}    ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${get_id_lo}    Get id lo tab Lo - HSD frm API     ${product_code}   ${input_tenlo}
    ${get_ExpireDate_lo}    Get ExpireDate lo tab Lo - HSD frm API        ${product_code}   ${input_tenlo}
    ${check_enddate}        get regexp matches    ${get_ExpireDate_lo}      \\d{4}-\\d{2}-\\d{2}
    ${ExpireDate_lo}        Convert date          ${check_enddate}[0]      result_format=%d/%m/%Y
    ${get_ton_kho_lo}       Get Onhand Lot in tab Lo - HSD frm API        ${product_code}    ${input_tenlo}
    ${so_luong_ban}         Evaluate     ${get_ton_kho_lo}+1
    ${headers}      Create Dictionary     Authorization=${bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}         set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"SaleChannelId": ${Sale_channel_id},"InvoiceDetails":[{"BasePrice":100000,"Price":100000,"Note":"ghi chú dòng 1","ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}},{"BasePrice":50000,"Price":50000,"Note":"ghi chú dòng 2","ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Contain    ${resp.text}     số lô ${ten_lo} - ${ExpireDate_lo} không đủ số lượng tồn kho.

Tạo hóa đơn lodate từ đơn đặt hàng
    [Arguments]     ${ten_kenh_ban}    ${ma_dh}    ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${product_id}   Get product id thr API    ${product_code}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${get_id_order}        Get Order Id Thr API    ${ma_dh}
    ${get_id_lo}    Get id lo tab Lo - HSD frm API     ${product_code}   ${input_tenlo}
    ${data}     set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien}, "SaleChannelId": ${Sale_channel_id},"OrderCode": "${ma_dh}","OrderId":"${get_id_order}","InvoiceDetails":[{"BasePrice":100000,"Price":100000,"ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    ${ma_hd_fbpos}     Get Data From Response Json    ${resp.json()}      $.Code
    [Return]     ${ma_hd_fbpos}

Tạo đơn hàng khuyến mại mua hàng tặng hàng khách lẻ và thêm dòng cho hàng KM
    [Documentation]         Tạo đơn mua hàng tặng hàng
    ...     ${ma_ct_km}     = mã chương trình KM hoặc tên ct km
    [Arguments]    ${ma_ct_km}    ${ma_hh_mua}     ${ma_hh_km}    ${so_luong_mua}      ${ten_kenh_ban}=Facebook
    ${retailer_id}    get retailerid
    # tt người dùng
    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    set variable     ${resp2.json()['Id']}
    ${given_name}    set variable     ${resp2.json()['CompareGivenName']}
    ${phone}    set variable     ${resp2.json()['MobilePhone']}
    ${email}    set variable     ${resp2.json()['Email']}
    ${compare_userName}      set variable     ${resp2.json()['CompareUserName']}
    ${username}     set variable     ${resp2.json()['UserName']}
    ## tt hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${product_code}      set variable     ${sp1_inf['Data'][0]['Code']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${unit_list_str}    set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_mua}
    ${hsd_hh_mua}    set variable     ${lodate1.json()['Data'][0]['Id']}
    # tt hàng hóa khuyến mại
    ${sp2_inf}    Lấy thông tin hàng hóa KV    ${ma_hh_km}
    ${ten_hh_km}    set variable     ${sp2_inf['Data'][0]['FullName']}
    ${hh_km_id}     set variable     ${sp2_inf['Data'][0]['Id']}
    ${hh_km_code}      set variable     ${sp2_inf['Data'][0]['Code']}
    ${unit_km}    set variable     ${sp2_inf['Data'][0]['UnitListStr']}
    ${gia_hh_km}      set variable     ${sp2_inf['Data'][0]['BasePrice']}
    ${lodate2}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_km}
    ${id_lo_sp_km_het_han}    set variable     ${lodate2.json()['Data'][0]['Id']}
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${ma_ct_km}
    ${campaign_id}      set variable    ${resp3.json()['Data'][0]['Id']}
    ${sale_promotion_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ###
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${gia_hh_mua}    convert to string    ${gia_hh_mua}
    ${gia_hh_km}    convert to string    ${gia_hh_km}
    ${amount}    evaluate    ${gia_hh_mua}*${so_luong_mua}
    ${product_discount}     evaluate    ${gia_hh_km}*${so_luong_mua}
    ${total_before_discount}    evaluate    ${amount}+${product_discount}
    ###
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}       retailercode=${RETAILER_NAME}    branchid=${BRANCH_ID}
    ${path}          catenate       /invoices
    ${invoices}    set variable    { "Invoice": { "BranchId": ${BRANCH_ID}, "RetailerId": ${retailer_id}, "CustomerId": null, "SoldById": ${sold_id}, "SoldBy": { "IdOld": 0, "CompareGivenName": "${given_name}", "CompareIsLimitedByTrans": false, "CompareIsShowSumRow": true, "CompareUserName": "${compare_userName}", "IsTimeSheetException": false, "HasNoTimeSheetPermisstion": false, "IsRequestFromCpanel": false, "Id": ${sold_id}, "Email": "${email}", "GivenName": "${given_name}", "MobilePhone": "${phone}", "CreatedDate": "", "IsActive": true, "IsAdmin": true, "RetailerId": ${retailer_id}, "UserName": "${username}", "Type": 0, "CreatedBy": 0, "CanAccessAnySite": false, "LocationName": "", "WardName": "", "isDeleted": false, "Permissions": [], "Apps": [], "Invoices": [], "Transfers1": [], "PriceBookUsers": [], "CashFlows": [], "Invoices1": [], "Orders": [], "Returns1": [], "Manufacturings": [], "DamageItems": [], "TokenApis": [], "SmsEmailTemplates": [], "BalanceAdjustments1": [], "PointAdjustments": [], "PointAdjustmentsCreatedBy": [], "NotificationSettings": [], "DamageItems1": [], "PurchaseOrders1": [], "PurchaseReturns1": [], "CostAdjustments": [], "Devices": [], "OrderSuppliers": [], "OrderSuppliers1": [], "UserDevices": [], "PayslipPayments": [], "PayslipPaymentAllocations": [] },
    ${invoice_detail}   set variable    "SaleChannelId": ${Sale_channel_id}, "OrderCode": "", "Code": "Hóa đơn 1", "Discount": 0, "DiscountRatio": null, "InvoiceDetails": [ { "BasePrice": ${gia_hh_mua}, "IsLotSerialControl": false, "IsBatchExpireControl": true, "IsRewardPoint": false, "Note": "", "Price": ${gia_hh_mua}, "ProductId": ${hh_mua_id}, "Quantity": ${so_luong_mua}, "ProductCode": "${product_code}", "ProductName": "${ten_hh_mua}", "Uuid": "", "ProductBatchExpireId": ${hsd_hh_mua}, "Unit": "${unit_list_str}", "SalePromotionId": null, "PriceByPromotion": null, "PromotionParentProductId": null }, { "BasePrice": ${gia_hh_km}, "IsLotSerialControl": false, "IsBatchExpireControl": true, "IsRewardPoint": false, "Note": "", "Price": ${gia_hh_km}, "ProductId": ${hh_km_id}, "Quantity": 1, "ProductCode": "${hh_km_code}", "Discount": ${gia_hh_km}, "ProductName": "${ten_hh_km}", "OriginPrice": ${gia_hh_km}, "Uuid": "", "ProductBatchExpireId": ${id_lo_sp_km_het_han}, "Unit": "${unit_km}", "SalePromotionId": ${sale_promotion_id}, "PromotionParentProductId": 2714639 }, { "BasePrice": ${gia_hh_km}, "IsLotSerialControl": false, "IsBatchExpireControl": true, "IsRewardPoint": false, "Note": "", "Price": ${gia_hh_km}, "ProductId": ${hh_km_id}, "Quantity": 1, "ProductCode": "${hh_km_code}", "Discount": ${gia_hh_km}, "ProductName": "${ten_hh_km}", "OriginPrice": ${gia_hh_km}, "Uuid": "", "ProductBatchExpireId": ${id_lo_sp_km_het_han}, "Unit": "${unit_km}", "SalePromotionId": ${sale_promotion_id}, "PromotionParentProductId": 2714639 } ],
    ${invoice_order_surcharges}     set variable    "InvoiceOrderSurcharges": [], "DeliveryDetail": { "PackageType": 0, "Weight": 500, "Length": 1, "Width": 1, "Height": 1, "Price": 0, "Type": 0, "TypeName": "", "Status": 1, "UsingPriceCod": 0, "UseDefaultPartner": false, "PartnerCode": null, "ExtraServicesData": { "ShipperNote": {}, "PaymentBy": {} }, "PartnerName": "", "ExpectedDeliveryText": "", "LocationName": "", "WardName": "" }, "UsingCod": 1, "Payments": [ { "Method": "Transfer", "MethodStr": "Chuyển khoản", "Amount": ${amount}, "AccountId": 0 } ], "Status": 1, "Total": ${amount}, "Surcharge": 0, "Type": 1, "Uuid": "", "addToAccount": "0", "PayingAmount": ${amount}, "Customer": null, "TotalBeforeDiscount": ${total_before_discount}, "ProductDiscount": ${product_discount}, "InvoicePromotions": [ { "Type": 6, "TargetType": 1, "SalePromotionId": ${sale_promotion_id}, "PromotionId": ${campaign_id}, "ProductId": null, "RelatedProductId": 2714639, "RelatedProductQty": 1, "ProductQty": 1, "CartItemUuid": "1678781788023611", "PromotionInfo": "${ma_ct_km}:\n                Khi mua 2 ${ma_hh_mua} - ${ten_hh_mua} \n                tặng 2 ${ma_hh_km} - ${ma_hh_km}", "PrintPromotionInfo": "Mua 2 cái ${ma_hh_mua} \n                tặng 2 cái ${ma_hh_km}", "ProductIds": "${hh_km_id}", "RelatedProductIds": "${hh_mua_id}", "RelatedCategoryIds": "" } ], "InvoiceWarranties": [], "Id": null, "FromFbPos": true } }
    ${body}    catenate    ${invoices}${invoice_detail}${invoice_order_surcharges}
    log    ${body}
    Create Session    API     ${API_URL}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo đơn hàng khách lẻ khuyến mại mua hàng giảm giá hàng với hàng KM có nhiều dòng
    [Documentation]         Tạo đơn mua 2 hàng sẽ được giảm giá 10% 2 hàng KM
    ...     ${ma_ct_km}     = mã chương trình KM hoặc tên ct km
    [Arguments]    ${ma_ct_km}    ${ma_hh_mua}     ${ma_hh_km}       ${ten_kenh_ban}=Facebook
    ${retailer_id}    get retailerid
    # tt người dùng
    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    set variable     ${resp2.json()['Id']}
    ${given_name}    set variable     ${resp2.json()['CompareGivenName']}
    ${phone}    set variable     ${resp2.json()['MobilePhone']}
    ${email}    set variable     ${resp2.json()['Email']}
    ${compare_userName}      set variable     ${resp2.json()['CompareUserName']}
    ${username}     set variable     ${resp2.json()['UserName']}
    ## tt hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${product_code}      set variable     ${sp1_inf['Data'][0]['Code']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${unit_list_str}    set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_mua}
    ${hsd_hh_mua}    set variable     ${lodate1.json()['Data'][0]['Id']}
    # tt hàng hóa khuyến mại
    ${sp2_inf}    Lấy thông tin hàng hóa KV    ${ma_hh_km}
    ${ten_hh_km}    set variable     ${sp2_inf['Data'][0]['FullName']}
    ${hh_km_id}     set variable     ${sp2_inf['Data'][0]['Id']}
    ${hh_km_code}      set variable     ${sp2_inf['Data'][0]['Code']}
    ${unit_km}    set variable     ${sp2_inf['Data'][0]['UnitListStr']}
    ${gia_hh_km}      set variable     ${sp2_inf['Data'][0]['BasePrice']}
    ${lodate2}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_km}
    ${id_lo_sp_km_het_han}    set variable     ${lodate2.json()['Data'][0]['Id']}
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${ma_ct_km}
    ${campaign_id}      set variable    ${resp3.json()['Data'][0]['Id']}
    ${sale_promotion_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ###
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${gia_hh_mua}    convert to string    ${gia_hh_mua}
    ${gia_hh_km}    convert to string    ${gia_hh_km}
    ${discount}     evaluate    ${gia_hh_km}*10/100
    ${product_discount}     evaluate    ${discount}*2
    ${total_before_discount}    evaluate    ${gia_hh_mua}*2+${gia_hh_km}*2
    ${amount}    evaluate    ${total_before_discount}-${product_discount}
    ###
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}       retailercode=${RETAILER_NAME}    branchid=${BRANCH_ID}
    ${path}          catenate       /invoices
    ${invoices}    set variable     { "Invoice": { "BranchId": ${BRANCH_ID}, "RetailerId": ${retailer_id}, "CustomerId": null, "SoldById": ${sold_id}, "SoldBy": { "IdOld": 0, "CompareGivenName": "${given_name}", "CompareIsLimitedByTrans": false, "CompareIsShowSumRow": true, "CompareUserName": "${compare_userName}", "IsTimeSheetException": false, "HasNoTimeSheetPermisstion": false, "IsRequestFromCpanel": false, "Id": ${sold_id}, "Email": "${email}", "GivenName": "${given_name}", "MobilePhone": "${phone}", "CreatedDate": "", "IsActive": true, "IsAdmin": true, "RetailerId": ${retailer_id}, "UserName": "${username}", "Type": 0, "CreatedBy": 0, "CanAccessAnySite": false, "LocationName": "", "WardName": "", "isDeleted": false, "Permissions": [], "Apps": [], "Invoices": [], "Transfers1": [], "PriceBookUsers": [], "CashFlows": [], "Invoices1": [], "Orders": [], "Returns1": [], "Manufacturings": [], "DamageItems": [], "TokenApis": [], "SmsEmailTemplates": [], "BalanceAdjustments1": [], "PointAdjustments": [], "PointAdjustmentsCreatedBy": [], "NotificationSettings": [], "DamageItems1": [], "PurchaseOrders1": [], "PurchaseReturns1": [], "CostAdjustments": [], "Devices": [], "OrderSuppliers": [], "OrderSuppliers1": [], "UserDevices": [], "PayslipPayments": [], "PayslipPaymentAllocations": [] },
    ${invoice_detail}   set variable    "SaleChannelId": ${Sale_channel_id}, "OrderCode": "", "Code": "Hóa đơn 1", "Discount": 0, "DiscountRatio": null, "InvoiceDetails": [ { "BasePrice": ${gia_hh_mua}, "IsLotSerialControl": false, "IsBatchExpireControl": true, "IsRewardPoint": false, "Note": "", "Price": ${gia_hh_mua}, "ProductId": ${hh_mua_id}, "Quantity": 1, "ProductCode": "${product_code}", "ProductName": "${ten_hh_mua}", "Uuid": "", "ProductBatchExpireId": ${hsd_hh_mua}, "Unit": "${unit_list_str}", "SalePromotionId": null, "PriceByPromotion": null, "PromotionParentProductId": null }, { "BasePrice": ${gia_hh_mua}, "IsLotSerialControl": false, "IsBatchExpireControl": true, "IsRewardPoint": false, "Note": "", "Price": ${gia_hh_mua}, "ProductId": ${hh_mua_id}, "Quantity": 1, "ProductCode": "${product_code}", "ProductName": "${ten_hh_mua}", "Uuid": "", "ProductBatchExpireId": ${hsd_hh_mua}, "Unit": "${unit_list_str}", "SalePromotionId": null, "PriceByPromotion": null, "PromotionParentProductId": null }, { "BasePrice": ${gia_hh_km}, "IsLotSerialControl": false, "IsBatchExpireControl": true, "IsRewardPoint": false, "Note": "", "Price": ${gia_hh_km}, "ProductId": ${hh_km_id}, "Quantity": 1, "ProductCode": "${hh_km_code}", "Discount": ${discount}, "DiscountRatio": 10, "ProductName": "${ten_hh_km}", "Uuid": "", "ProductBatchExpireId": ${id_lo_sp_km_het_han}, "Unit": "${unit_km}", "SalePromotionId": ${sale_promotion_id}, "PromotionParentProductId": 2714639 }, { "BasePrice": ${gia_hh_km}, "IsLotSerialControl": false, "IsBatchExpireControl": true, "IsRewardPoint": false, "Note": "", "Price": ${gia_hh_km}, "ProductId": ${hh_km_id}, "Quantity": 1, "ProductCode": "${hh_km_code}", "Discount": ${discount}, "DiscountRatio": 10, "ProductName": "${ten_hh_km}", "Uuid": "", "ProductBatchExpireId": ${id_lo_sp_km_het_han}, "Unit": "${unit_km}", "SalePromotionId": ${sale_promotion_id}, "PromotionParentProductId": 2714639 } ],
    ${invoice_order_surcharges}     set variable    "InvoiceOrderSurcharges": [], "DeliveryDetail": null, "UsingCod": 0, "Payments": [ { "Method": "Transfer", "MethodStr": "Chuyển khoản", "Amount": ${amount}, "AccountId": 0 } ], "Total": ${amount}, "Surcharge": 0, "Type": 1, "Uuid": "", "addToAccount": "0", "PayingAmount": ${amount}, "Customer": null, "TotalBeforeDiscount": ${total_before_discount}, "ProductDiscount": ${product_discount}, "InvoicePromotions": [ { "SalePromotionId": ${sale_promotion_id}, "Type": 5, "TargetType": 1, "TargetProductId": ${hh_mua_id}, "PromotionId": ${campaign_id}, "ProductId": null, "RelatedProductId": ${hh_mua_id}, "DiscountRatio": 10, "RelatedProductQty": 2, "ProductQty": 2, "CartItemUuid": "", "PromotionInfo": "mua 2 hhA giảm 10% hhB:\n                Khi mua 1 AutoFBPosProductLodate - AutoFBPosProductLodate - (cái), 1 AutoFBPosProductLodate - AutoFBPosProductLodate - (cái)  giảm giá 10%\n                cho 2 hhlodatekm1 - hhlodatekm1", "PrintPromotionInfo": "Mua 1 cái AutoFBPosProductLodate, 1 cái AutoFBPosProductLodate  giảm giá\n                10%\n                                                cho 2 cái hhlodatekm1", "ProductIds": "${hh_km_id}", "RelatedProductIds": "${hh_mua_id},${hh_mua_id}", "RelatedCategoryIds": "" } ], "InvoiceWarranties": [], "Id": null, "FromFbPos": true } }
    ${body}    catenate    ${invoices}${invoice_detail}${invoice_order_surcharges}
    log    ${body}
    Create Session    API     ${API_URL}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo đơn hàng khuyến mại giá bán hàng hóa theo số lượng mua
    [Documentation]         Tạo đơn mua 2 hàng A sẽ được giảm giá hàng A còn =20k
    ...     ${ma_ct_km}     = mã chương trình KM hoặc tên ct km
    [Arguments]    ${ma_ct_km}    ${ma_hh_mua}     ${ten_kenh_ban}=Facebook
    ${retailer_id}    get retailerid
    # tt người dùng
    ${resp2}     Lấy thông tin tài khoản đang sử dụng
    ${sold_id}    set variable     ${resp2.json()['Id']}
    ${given_name}    set variable     ${resp2.json()['CompareGivenName']}
    ${phone}    set variable     ${resp2.json()['MobilePhone']}
    ${email}    set variable     ${resp2.json()['Email']}
    ${compare_userName}      set variable     ${resp2.json()['CompareUserName']}
    ${username}     set variable     ${resp2.json()['UserName']}
    ## tt hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${product_code}      set variable     ${sp1_inf['Data'][0]['Code']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${unit_list_str}    set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${ma_hh_mua}
    ${hsd_hh_mua}    set variable     ${lodate1.json()['Data'][0]['Id']}
    # Lấy thông tin khuyến mại trong mã KM
    ${resp3}    Lấy thông tin chương trình khuyến mại    ${ma_ct_km}
    ${campaign_id}      set variable    ${resp3.json()['Data'][0]['Id']}
    ${sale_promotion_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ###
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${gia_hh_mua}    convert to string    ${gia_hh_mua}
    ${discount}     evaluate    ${gia_hh_mua}-20000
    ${total_before_discount}    evaluate    ${gia_hh_mua}*2
    ${product_discount}     evaluate    ${total_before_discount}-40000
    ###
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}       retailercode=${RETAILER_NAME}    branchid=${BRANCH_ID}
    ${path}          catenate       /invoices
    ${invoices}    set variable     { "Invoice": { "BranchId": ${BRANCH_ID}, "RetailerId": ${retailer_id}, "CustomerId": null, "SoldById": ${sold_id}, "SoldBy": { "IdOld": 0, "CompareGivenName": "${given_name}", "CompareIsLimitedByTrans": false, "CompareIsShowSumRow": true, "CompareUserName": "${compare_userName}", "IsTimeSheetException": false, "HasNoTimeSheetPermisstion": false, "IsRequestFromCpanel": false, "Id": ${sold_id}, "Email": "${email}", "GivenName": "${given_name}", "MobilePhone": "${phone}", "CreatedDate": "", "IsActive": true, "IsAdmin": true, "RetailerId": ${retailer_id}, "UserName": "${username}", "Type": 0, "CreatedBy": 0, "CanAccessAnySite": false, "LocationName": "", "WardName": "", "isDeleted": false, "Permissions": [], "Apps": [], "Invoices": [], "Transfers1": [], "PriceBookUsers": [], "CashFlows": [], "Invoices1": [], "Orders": [], "Returns1": [], "Manufacturings": [], "DamageItems": [], "TokenApis": [], "SmsEmailTemplates": [], "BalanceAdjustments1": [], "PointAdjustments": [], "PointAdjustmentsCreatedBy": [], "NotificationSettings": [], "DamageItems1": [], "PurchaseOrders1": [], "PurchaseReturns1": [], "CostAdjustments": [], "Devices": [], "OrderSuppliers": [], "OrderSuppliers1": [], "UserDevices": [], "PayslipPayments": [], "PayslipPaymentAllocations": [] },
    ${invoice_detail}   set variable    "SaleChannelId": ${Sale_channel_id}, "OrderCode": "", "Code": "Hóa đơn 1", "Discount": 0, "DiscountRatio": null, "InvoiceDetails": [ { "BasePrice": ${gia_hh_mua}, "IsLotSerialControl": false, "IsBatchExpireControl": true, "IsRewardPoint": false, "Note": "", "Price": ${gia_hh_mua}, "ProductId": ${hh_mua_id}, "Quantity": 2, "ProductCode": "${product_code}", "Discount": ${discount}, "DiscountRatio": null, "ProductName": "${ten_hh_mua}", "Uuid": "", "ProductBatchExpireId": ${hsd_hh_mua}, "Unit": "${unit_list_str}", "SalePromotionId": ${sale_promotion_id}, "PriceByPromotion": 20000, "PromotionParentProductId": ${hh_mua_id} } ],
    ${invoice_order_surcharges}     set variable    "InvoiceOrderSurcharges": [], "DeliveryDetail": null, "UsingCod": 0, "Payments": [ { "Method": "Transfer", "MethodStr": "Chuyển khoản", "Amount": 40000, "AccountId": 0 } ], "Total": 40000, "Surcharge": 0, "Type": 1, "Uuid": "", "addToAccount": "0", "PayingAmount": 40000, "Customer": null, "TotalBeforeDiscount": ${total_before_discount}, "ProductDiscount": ${product_discount}, "InvoicePromotions": [ { "Type": 8, "TargetType": 1, "SalePromotionId": ${sale_promotion_id}, "PromotionId": ${campaign_id}, "ProductId": ${hh_mua_id}, "ProductPrice": 20000, "ProductQty": 2, "RelatedProductId": ${hh_mua_id}, "CartItemUuid": "", "PromotionInfo": "CTKM giá bán theo số lượng mua:\n                Khi mua 2 AutoFBPosProductLodate - AutoFBPosProductLodate - (cái)\n                giá 20,000", "PrintPromotionInfo": "Mua từ 2 cái AutoFBPosProductLodate\n                giá 20,000", "RelatedProductIds": "2714639", "RelatedCategoryIds": "", "PromotionApplicationType": "" } ], "InvoiceWarranties": [], "Id": null, "FromFbPos": true } }
    ${body}    catenate    ${invoices}${invoice_detail}${invoice_order_surcharges}
    log    ${body}
    Create Session    API     ${API_URL}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo đơn hàng lodate nhiều dòng
    [Arguments]     ${product_name}
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${product_name}
    ${fullname}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${price}          set variable    ${sp1_inf['Data'][0]['BasePrice']}
    ${product_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${product_code}      set variable     ${sp1_inf['Data'][0]['Code']}
    ${lodate1}    Lấy thông tin lô - hạn sử dụng của hàng lodate    ${product_name}
    ${hsd}    set variable     ${lodate1.json()['Data'][0]['Id']}
    ${discount}     evaluate    ${price}*50/100
    ${price_after_discount}     evaluate     ${price}-${discount}
    ${total_price}   evaluate    ${price_after_discount}+${price}
    ${path}          catenate       /invoices?v=1&widgetVersion=v3
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    ${body}    catenate    { "Invoice": { "BranchId": ${BranchId}, "DeliveryDetail": { "Address": "", "Height": 1, "Length": 1, "OrderService": "", "Price": 0, "Products": "[{"name":"${fullname}","quantity":1},{"name":"${fullname}","quantity":1}]", "Receiver": "McVPb", "SenderAddress": "1", "SenderLocationId": 0, "SenderMobile": "0374656378", "SenderWardId": 0, "Status": 1, "TotalPrice": ${total_price}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 1, "Weight": 500, "Width": 1 }, "Discount": 0, "FromFbPos": true, "InvoiceDetails": [ { "Discount": 0, "IsBatchExpireControl": true, "IsMaster": true, "OrderDetailId": 0, "Price": ${price}, "ProductBatchExpireId": ${hsd}, "ProductCode": "${product_code}", "ProductId": ${product_id}, "Quantity": 1 }, { "Discount": ${price_after_discount}, "DiscountRatio": 50, "IsBatchExpireControl": true, "IsMaster": false, "OrderDetailId": 0, "Price": ${price}, "ProductBatchExpireId": ${hsd}, "ProductCode": "${product_code}", "ProductId": ${product_id}, "Quantity": 1 } ], "Payments": [ { "Amount": ${total_price}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${total_price}, "PriceBookId": 0, "SaleChannelId": 369581, "SoldById": 1310980, "Total": ${total_price}, "TotalInvoice": ${total_price}, "TotalPaymentInvoice": ${total_price}, "UsingCod": 1 } }
    log    ${body}
    Create Session    API     ${API_URL_MOBILE}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}