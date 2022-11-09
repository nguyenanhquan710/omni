*** Variables ***
${browser}                  headlesschrome
${web_url}                  https://testz14.kiotviet.vn/man/#/
${retry}                    5
${retry_interval}           25s
${timeout}                  30
${max_retries}              3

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
${API_URL}                  https://testz14.kiotviet.vn/api     #https://api-man.kiotviet.vn/api
${CHANNEL_API}              https://testz14.kiotviet.vn/api   #https://api-man.kiotviet.vn/api
${BRANCH_ID}                1240903
${LATESTBRANCH}             LatestBranch_1139555_1310980
${URL}                      https://testz14.kiotviet.vn
${USER_ADMIN}               admin
${USER_ND}                  admin
${USER_PASSWORD}            123
${RETAILER_NAME}            testz14
${SALE_API_URL}             https://sale.kiotapi.com/api
${PROMO_API}                https://kvpos.com:3209/api
${WARRANTY_API}             https://kvpos.com:53310/api
${TIMESHEET_API}            https://kvpos.com:55010
${API_REQUEST_URL}          https://api-man.kiotviet.vn/api

${fb_pos_bearertoken}       Bearer eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiIsImtpZCI6IndYYSJ9.eyJpc3MiOiJrdnNzand0Iiwic3ViIjoxMzg0MjM0LCJpYXQiOjE2NjcyMDA4NDAsImV4cCI6MTY2OTYyMDA0MCwicHJlZmVycmVkX3VzZXJuYW1lIjoiYWRtaW4iLCJyb2xlcyI6WyJVc2VyIl0sImt2dXNldGZhIjowLCJrdndhaXRvdHAiOjAsImt2c2VzIjoiNGY4NDcxY2IyNDZhNDQ5Nzk4ZjE5NTgxYmQ3ZjcwOGMiLCJrdnVpZCI6MTM4NDIzNCwia3ZsYW5nIjoidmktVk4iLCJrdnV0eXBlIjowLCJrdnVsaW1pdCI6IkZhbHNlIiwia3Z1YWRtaW4iOiJUcnVlIiwia3Z1YWN0IjoiVHJ1ZSIsImt2dWxpbWl0dHJhbnMiOiJGYWxzZSIsImt2dXNob3dzdW0iOiJUcnVlIiwia3ZiaWQiOjEyMTEwNzIsImt2cmluZGlkIjoxMCwia3ZyY29kZSI6InRlc3R6MTQiLCJrdnJpZCI6MTQ1MTI1Niwia3Z1cmlkIjoxNDUxMjU2LCJrdnJnaWQiOjE0LCJwZXJtcyI6IiJ9.cqT-buPBTGRjSeprcmn90WCt5BJox7382bUEkc3eUJOrIiAJVRQ2Qd3D42-nj8C7wrZ5ePpzjQUDJ_q4LJCskzuV4vDGj8XwaWFO4zPQxPzCUQU2PyB4pkZB4ZLB2aVmVVd638T0BvS0W3eS1yskyctwHedTbtkCBXZ0DCembEouiG65yob984LXAaIXhU_JD0OH6h3ayaLrf5e6WTzg1FuH5cYBTVsPqjJtElnlsTmwRG6P2lr--oocY3mSaeL_l2MAyG-w3Ac1XiB8pgHQSQGB6rSltBgpCFUQaP39HWUh87TziNRqgxOXABEm-MHBuTyYjKGKtYcpskR2b_0xKA
${fb_pos_retailer_id}       1451256
${fb_pos_api_endpoint}      https://fbc.kiotapi.com


