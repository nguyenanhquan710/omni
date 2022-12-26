*** Variables ***
${browser}                  headlesschrome
${web_url}                  https://xteamtestauto01.kiotviet.vn/man/#/
${retry}                    4
${retry_interval}           25s
${timeout}                  10
${max_retries}              10

#KV
${account}                  admin
${password}                 123
#Shopee Shop
${ban_hang_shopee}          https://banhang.shopee.vn/
${shopee_shop}              kiotviet_test2021
${shopee_api_endpoint}      https://partner.shopeemobile.com
${shopee_api_partner_id}    2002879
${shopee_api_secret_key}    ee722c09999b130b71294cabe9647a1cd79447d1baa72cb5461d6cbe1ee7d676
${shopee_api_shop_id}       39732564
${shopee_auth_id}           474990

#shopee shop 2
${shopee_shope_2}           anzinshop
#Lazada Shop
${lazada_api_endpoint}      https://api.lazada.vn/rest
${lazada_access_token}      50000700f32Bk5nraaagYfowgSSi7ijUhKxVGoHOmvlq1eb940eezFlxODB3chy
${lazada_app_key}           101343
${lazada_sign_method}       sha256
${lazada_secret_key}        fq3PbbVkM8dGjPTUewuTBRCWAlO1yuql
${lazada_shop}              QUẦN ÁO BABY
${lazada_api_shop_id}       200165964007
${lazada_auth_id}           830
#Tiki Shop
${tiki_api_endpoint}        https://api.tiki.vn
${tiki_bearer_token}        mcVDVLNKi3SkQBisgtM7rrFE8m0L22AOJ3_LXyMolDA.Bmwf9ipB7ak3F376xqkxjATgR08lQoywWQvNo1LlIK4
${tiki_shop}                KiotViet
${tiki_auth_id}             828
${tiki_api_shop_id}         110571
#Sendo Shop
${sendo_api_endpoint}       https://open.sendo.vn
${sendo_shop_key}           4fae271f909940dcb81c570cdbc34f56
${sendo_secret_key}         1d16c82e0ad94938ba5f31d2c49ae051
${sendo_shop}               KiotvietTest
${sendo_auth_id}            923
${sendo_api_shop_id}        852139
#Tiktok Shop
${tiktok_shop}              An95 Store
${tiktok_auth_id}           831
${tiktok_app_key}           4i6kpg
${tiktok_app_secret}        491abd465c7fcbd353af8e077a5810db764662fd
${tiktok_bearer_token}      ROW_g-hk6AAAAABStHkgIse9WUFEUs1cF4T71IXrTY11jqU1DifkfgxnG7miGrcnBacaY1n9gFWYVn7Ofde_f-kHJnPhLol5ushn
${tiktok_api_shop_id}       7494627850020292845

#Api
${XTEAM_TOOL_URL}           https://xteam-internal-tools.kiotonline.com
${API_URL}                  https://testz1.kiotviet.vn/api
${CHANNEL_API}              https://testz1.kiotviet.vn
${BRANCH_ID}                172909
${LATESTBRANCH}             LatestBranch_1139555_1310980
${URL}                      https://testz1.kiotviet.vn
${CHANNEL_API}              https://testz1.kiotviet.vn/api
${USER_ADMIN}               admin
${USER_ND}                  admin
${USER_PASSWORD}            123
${RETAILER_NAME}            testz1
${SALE_API_URL}             https://sale.kiotapi.com/api
${PROMO_API}                https://kvpos.com:3209/api
${WARRANTY_API}             https://kvpos.com:53310/api
${TIMESHEET_API}            https://kvpos.com:55010
${API_REQUEST_URL}          https://api-man2.kiotviet.vn

${fb_pos_bearertoken}       Bearer eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiIsImtpZCI6IndYYSJ9.eyJpc3MiOiJrdnNzand0Iiwic3ViIjoxMzEwOTgwLCJpYXQiOjE2NTY2NDE3NjQsImV4cCI6MTY1OTA2MDk2NCwicHJlZmVycmVkX3VzZXJuYW1lIjoiYWRtaW4iLCJyb2xlcyI6WyJVc2VyIl0sImt2c2VzIjoiZmE4OGUwMzBlNzM4NDViOWJmYzk2MzgyNmE2ODgyOWQiLCJrdnVpZCI6MTMxMDk4MCwia3Z1dHlwZSI6MCwia3Z1bGltaXQiOiJGYWxzZSIsImt2dWFkbWluIjoiVHJ1ZSIsImt2dWFjdCI6IlRydWUiLCJrdnVsaW1pdHRyYW5zIjoiRmFsc2UiLCJrdnVzaG93c3VtIjoiVHJ1ZSIsImt2YmlkIjoxMzA2MDAwLCJrdnJpbmRpZCI6OSwia3ZyY29kZSI6Inh0ZWFtdGVzdGF1dG8wMSIsImt2cmlkIjoxMTM5NTU1LCJrdnVyaWQiOjExMzk1NTUsImt2cmdpZCI6MzYsInBlcm1zIjoiIn0.ZnniOWlYZCORnaKlMa065D80qlQ9oLQ9baxbhoUNywtNA0UGPHYOuDPqp0MHt_wzxUPaCSNVAtDy2LhQU34HZOUYCQ2kcC8QNoHoFn577rdrWtAadx_cmjQSzrYryx26RGBcu9k-DktgH5nWE4bmR5D-dsLxWaEcBJibf37eqOdKWSvuxwczQow5kB7l4aAT2U8HtnXKkGoO8A7YocbuJ0x2tAtMOjvY4XSBgt7kf0ytecZX93cwaYsn3JZanHSalyDmNSFmxBXhQq2SiJZfEdOAL2tsyzlGwMYP10aFXycoQux2FuA5NOtpOHkiJFabzERMLoXGO1Mtm_EmgRv1Jw
${fb_pos_retailer_id}       1139555
${fb_pos_api_endpoint}      https://fbc.kiotapi.com
${endpoint_kvpos_oders}     https://kol.kiotonline.com