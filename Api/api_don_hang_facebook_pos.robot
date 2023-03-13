*** Settings ***
Resource          api_access.robot
Resource          ../Api/Pos_Online/api_facebook_pos.robot
Resource          ../Common/Prepare/Hang_hoa/Sources/thietlap.robot
Resource          Facebook/api_chuong_trinh_khuyen_mai.robot
*** Keywords ***
Lấy thông tin khách hàng FB theo SocialId
    [Arguments]    ${social_id}     ${page_id}
    ${path}     set variable    /customers/findbysocialid?SocialIds=${social_id},${social_id},${social_id}&SocialId=${social_id}&PageIdFacebook=${page_id}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    Create Session    lolo1    ${API_URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    ${path}    headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]     ${resp}

Tạo hóa đơn lodate tham gia khuyến mại hóa đơn
    [Documentation]         Tạo CTKM "KM1" mua hàng lô A giảm giá 10 % hàng lô B (body của request là hàng hóa của 1 hàng A và 1 hàng B)
    ...     ${ma_ct_km}     = mã chương trình KM hoặc tên ct km
    [Arguments]    ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}     ${ma_hh_giam_gia}    ${so_luong_hh}
    ${retailer_id}    get retailerid
    # tt khách hàng
    ${resp1}    Lấy thông tin khách hàng FB theo SocialId     ${social_id}     ${page_id}
    ${cust_id}    set variable     ${resp1.json()['Id']}
    ${ten_kh}    get value from json     ${resp1.json()}    $..Name
    ${ma_kh}    get value from json     ${resp1.json()}    $..Code
    ${sdt_kh}    get value from json     ${resp1.json()}    $..ContactNumber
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
    ${sale_id}    set variable    ${resp3.json()['Data'][0]['SalePromotions'][0]['Id']}
    ${promotion_id}    set variable    ${resp3.json()['Data'][0]['Id']}
    ${giam_gia}    evaluate     (${percent}*${gia_hh_giam_gia})/100
    ${giam_gia_tong}    evaluate     (${so_luong_hh}*${percent}*${gia_hh_giam_gia})/100
    ${tien_hang}    evaluate     (${gia_hh_mua}*${so_luong_hh}+${gia_hh_giam_gia}*${so_luong_hh})-${giam_gia_tong}
    ###
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable     {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${retailer_id},"CustomerId":${cust_id},"SoldById":${sold_id},"SoldBy":{"IdOld":0,"CompareGivenName":"${given_name}","CompareIsLimitedByTrans":false,"CompareIsShowSumRow":true,"CompareUserName":"Admin","IsTimeSheetException":false,"HasNoTimeSheetPermisstion":false,"IsRequestFromCpanel":false,"Id":${sold_id},"Email":"","GivenName":"${given_name}","MobilePhone":"${phone}","CreatedDate":"","IsActive":true,"IsAdmin":true,"RetailerId":${retailer_id},"UserName":"Admin","Type":0,"CreatedBy":0,"CanAccessAnySite":false,"LocationName":"","WardName":"","isDeleted":false,"Permissions":[],"Apps":[],"Invoices":[],"Transfers1":[],"PriceBookUsers":[],"CashFlows":[],"Invoices1":[],"Orders":[],"Returns1":[],"Manufacturings":[],"DamageItems":[],"TokenApis":[],"SmsEmailTemplates":[],"BalanceAdjustments1":[],"PointAdjustments":[],"PointAdjustmentsCreatedBy":[],"NotificationSettings":[],"DamageItems1":[],"PurchaseOrders1":[],"PurchaseReturns1":[],"CostAdjustments":[],"Devices":[],"OrderSuppliers":[],"OrderSuppliers1":[],"UserDevices":[],"PayslipPayments":[],"PayslipPaymentAllocations":[]},"SaleChannelId":369581,"OrderCode":"","Code":"Hóa đơn 1","Discount":0,"DiscountRatio":null,"InvoiceDetails":[{"BasePrice":${gia_hh_mua},"IsLotSerialControl":false,"IsBatchExpireControl":true,"IsRewardPoint":false,"Note":"","Price":${gia_hh_mua},"ProductId":${hh_mua_id},"Quantity":${so_luong_hh},"ProductCode":"${ma_hh_mua}","ProductName":"${ten_hh_mua}","Uuid":"16${ui_id}413","ProductBatchExpireId":${hsd_hh1},"Unit":"${unit_lodate}","SalePromotionId":null,"PriceByPromotion":null,"PromotionParentProductId":null},{"BasePrice":${gia_hh_giam_gia},"IsLotSerialControl":false,"IsBatchExpireControl":true,"IsRewardPoint":false,"Note":"","Price":${gia_hh_giam_gia},"ProductId":${hh_giam_gia_id},"Quantity":${so_luong_hh},"ProductCode":"${ma_hh_giam_gia}","Discount":${giam_gia},"DiscountRatio":${percent},"ProductName":"${ten_hh_giam_gia}","Uuid":"16${ui_id}433","ProductBatchExpireId":${hsd_hh2},"Unit":"${unit_lodate}","SalePromotionId":${sale_id},"PromotionParentProductId":${hh_mua_id}}],"InvoiceOrderSurcharges":[{"__type":"KiotViet.Persistence.Surcharge, KiotViet.Persistence","IdOld":0,"Id":302486,"Code":"THK000001","Name":"1","ForAllBranch":true,"Value":50000,"isActive":true,"isAuto":true,"RetailerId":${retailer_id},"CreatedDate":"2021-12-29T10:58:21.1370000+07:00","CreatedBy":${sold_id},"SurchargeBranches":[],"InvoiceOrderSurcharges":[],"SurValue":50000,"SurchargeId":302486,"Price":50000}],"DeliveryDetail":{"PackageType":0,"Weight":500,"Length":1,"Width":1,"Height":1,"Price":0,"Type":0,"TypeName":"","Status":1,"UsingPriceCod":0,"UseDefaultPartner":false,"PartnerCode":null,"Receiver":"${ten_kh}[0]","ContactNumber":"${sdt_kh}[0]","LocationName":"","WardName":"","LastLocation":"","LastWard":"","CustomerId":${cust_id},"CustomerCode":"${ma_kh}[0]","ExtraServicesData":{"ShipperNote":{},"PaymentBy":{}},"PartnerName":"","ExpectedDeliveryText":""},"UsingCod":1,"Payments":[{"Method":"Transfer","MethodStr":"Chuyển khoản","Amount":${tien_hang},"AccountId":0}],"Status":1,"Total":${tien_hang},"Surcharge":50000,"Type":1,"Uuid":"1678${ui_id}75223","addToAccount":"0","PayingAmount":${tien_hang},"Customer":{"Id":${cust_id},"Type":0,"Code":"${ma_kh}[0]","Name":"${ten_kh}[0]","Gender":false,"ContactNumber":"${sdt_kh}[0]","Email":"test@123.cv","RetailerId":${retailer_id},"Debt":0,"ModifiedDate":"2023-03-13T10:26:29.7300000+07:00","CreatedDate":"2022-12-05T23:52:10.7670000+07:00","CreatedBy":${sold_id},"LocationName":"","Uuid":"167${ui_id}659","IsActive":true,"BranchId":${BRANCH_ID},"Avatar":"${avatar}[0]","WardName":"","LastTradingDate":"2023-03-13T10:26:29.2830000+07:00","isDeleted":false,"Revision":"AAAAADg5a9g=","SearchNumber":"${sdt_kh}[0]","HashNumber":"040875651DECD4386371099D4A6953071FA36701","HashLastestNumber":"4271EE4F2AE2C78F581108F8F4BEE79993456484","CustomerGroupDetails":[],"CustomerSocials":[],"AddressBooks":[],"PaymentAllocation":[],"CustomerSupplierCombines":[],"IdOld":0,"CompareCode":"${ma_kh}[0]","CompareName":"${ten_kh}[0]","GenderName":"Nữ","MustUpdateDebt":false,"MustUpdatePoint":false,"InvoiceCount":0,"IsCusSupCombine":false,"ConfirmAdjustDebt":0,"ActiveMergeCusSup":false,"DisableReplicateKyc":false,"IsOptimizeUpdateKyc":false,"ConversationId":"${conversation_id}[0]","CusDiscountGroups":[],"Groups":false},"TotalBeforeDiscount":27${giam_gia},"ProductDiscount":${giam_gia_tong},"InvoicePromotions":[{"SalePromotionId":${sale_id},"Type":5,"TargetType":1,"TargetProductId":${hh_mua_id},"PromotionId":${promotion_id},"ProductId":${hh_giam_gia_id},"RelatedProductId":${hh_mua_id},"DiscountRatio":${percent},"RelatedProductQty":2,"ProductQty":2,"CartItemUuid":"16786${ui_id}413","ProductIds":"${hh_giam_gia_id}","RelatedProductIds":"${hh_mua_id}","RelatedCategoryIds":""}],"InvoiceWarranties":[],"Id":null,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]     ${resp}

Tạo hóa đơn lodate trên facebook pos
    [Arguments]    ${ten_page}      ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${page_id}          Lấy pageId trong danh sách facebook page    ${ten_page}
    ${conversation_id}  Lấy id tin nhắn đầu tiên                    ${page_id}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${get_id_lo}    Get id lo tab Lo - HSD frm API     ${product_code}   ${input_tenlo}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"InvoiceDetails":[{"BasePrice":100000,"Price":100000,"ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    [Return]    ${resp.json()['Code']}

Tạo hóa đơn lodate có nhiều dòng trên facebook pos
    [Arguments]    ${ten_page}      ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${page_id}          Lấy pageId trong danh sách facebook page    ${ten_page}
    ${conversation_id}  Lấy id tin nhắn đầu tiên                    ${page_id}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${get_id_lo}    Get id lo tab Lo - HSD frm API     ${product_code}   ${input_tenlo}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"InvoiceDetails":[{"BasePrice":100000,"Price":100000,"Note":"ghi chú dòng 1","ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}},{"BasePrice":50000,"Price":50000,"Note":"ghi chú dòng 2","ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    [Return]    ${resp.json()['Code']}