# Frame coverage: Home, wallets, Send and Rates (Personal)

Audit of design 3371_1552 (Home, without the KYC groups), 3833_112604 (Send) and 3430_6095 (Rates) against the app, 2026-12-08. Status: matches (rendered as drawn), fixed (the frame had a defect and the app follows the corrected text), gap (not drawn or not buildable, needed design number).

Open gaps by group (frames not drawn, so nothing to compare):

- Transactions detail fee row and variants: N4. Paging, loading and error rows: N26, N221.
- Send amount, review, PIN and result for US, Euro, South Africa, Mobile money, Ghana, India, Hong Kong, Stablecoin: N36 (the same flow screens render them, the frames stop at the pickers).
- Conversion failed result: N220. Wallet and Withdraw loading and error states: N25, N28, N101.
- Promo banner tap: N21. Rates input for the waitlist: N11.

Counts: 144 frames, 130 matches, 14 fixed, 0 gap.

Checked specifically: the transaction Type filter draws All type, Conversion, Withdrawal, Funding and the app lists exactly those (the mock serves the three types, All type is added by the sheet). The detail frame draws Recipient, Exchange rate, Transaction type, Status, Date & Time, Reference, Description in that order and the app renders the same rows in the same order; the frame has no fee row, so none is shown (N4 narrowed to the fee and the status variants).

| Frame file | What it shows | App file | App state | Status |
|---|---|---|---|---|
| 3371_1552/3995_171758.png | Home: Wallet / The first deposit is free / Add funds by bank transfer with z | lib/view/home/widgets/first_deposit_sheet.dart | The first deposit is free sheet | matches |
| 3371_1552/3723_49506.png | Home: Hi, Ebube / Rewards / No transactions / Your transaction will appear h | lib/view/home/home_screen.dart | Home with the empty transactions state | matches |
| 3371_1552/3679_40199.png | Home: Hi, Ebube / Rewards / No transactions / Your transaction will appear h | lib/view/home/home_screen.dart | Home with the empty transactions state | matches |
| 3371_1552/3722_48598.png | Home: Hi, Ebube / Rewards / No transactions / Your transaction will appear h | lib/view/home/home_screen.dart | Home with the empty transactions state | matches |
| 3371_1552/3679_39810.png | Home: Hi, Ebube / Rewards | lib/view/home/home_screen.dart | Home with balance card, banners and recent transactions | matches |
| 3371_1552/3721_48589.png | Home: Hi, Ebube / Rewards | lib/view/home/home_screen.dart | Home with balance card, banners and recent transactions | matches |
| 3371_1552/3680_51712.png | Home: Hi, Ebube / Wallet / Verify your account / In order to proceed, we nee | lib/view/home/home_screen.dart | Verify your account notice sheet for an unverified user | matches |
| 3371_1552/3493_18488.png | Add money: Hi, Zolan / Total Balance / $40,000.00 / Start Verification / Submit y | lib/view/home/home_screen.dart | Home with the KYC card, wallet sheet behind | matches (foreground sheet; the blurred Home behind is an older layout with Total Balance and Start Verification, not built, the current Home follows the newest Home frames) |
| 3371_1552/3543_23647.png | Add money: Hi, Zolan / Total Balance / $40,000.00 / Start Verification / Submit y | lib/view/wallet/add_money_screen.dart | Add Money sheet with method choice | matches (foreground sheet; the blurred Home behind is an older layout with Total Balance and Start Verification, not built, the current Home follows the newest Home frames) |
| 3371_1552/3543_23923.png | Add money: Hi, Zolan / Total Balance / $40,000.00 / Start Verification / Submit y | lib/view/wallet/add_money_screen.dart | Bank Transfer details with I have paid | matches (foreground sheet; the blurred Home behind is an older layout with Total Balance and Start Verification, not built, the current Home follows the newest Home frames) |
| 3371_1552/3543_24205.png | Add money: Hi, Zolan / Total Balance / $40,000.00 / Start Verification / Submit y | lib/view/wallet/add_money_screen.dart | Bank Transfer details with I have paid | matches (foreground sheet; the blurred Home behind is an older layout with Total Balance and Start Verification, not built, the current Home follows the newest Home frames) |
| 3371_1552/3570_29477.png | Notifications:  | lib/view/home/notifications_screen.dart | Notifications with For you and General tabs, or the No notification empty state | matches |
| 3371_1552/3964_268661.png | Notifications: No notification / Your notification will appear here | lib/view/home/notifications_screen.dart | Notifications with For you and General tabs, or the No notification empty state | matches |
| 3371_1552/3582_32130.png | Convert: Balance: ₦22,630 | lib/view/wallet/convert_screen.dart | Convert with balance strip, rate rows and Insufficient balance state | matches |
| 3371_1552/3582_32319.png | Convert: Balance: ₦22,630 | lib/view/wallet/convert_screen.dart | Convert with balance strip, rate rows and Insufficient balance state | matches |
| 3371_1552/3582_32548.png | Convert: Balance:₦22,630 / Insufficient balance | lib/view/wallet/convert_screen.dart | Convert with balance strip, rate rows and Insufficient balance state | matches |
| 3371_1552/3609_22234.png | Convert: Balance:₦22,630 | lib/view/wallet/convert_screen.dart | Convert with balance strip, rate rows and Insufficient balance state | matches |
| 3371_1552/3594_17683.png | Convert: Conversion suucessful / Your money has been sent successfully to the r | lib/view/wallet/convert_success_screen.dart | Conversion successful result (typo fixed, N105) | fixed (frame typo corrected (N105)) |
| 3371_1552/3942_262516.png | Convert crypto: Balance: ₦22,630 | lib/view/wallet/convert_screen.dart | Convert from or to a stablecoin wallet | matches |
| 3371_1552/3942_262539.png | Convert crypto: Balance: ₦22,630 | lib/view/wallet/convert_screen.dart | Convert from or to a stablecoin wallet | matches |
| 3371_1552/3942_262562.png | Convert crypto: Balance:₦22,630 / Insufficient balance | lib/view/wallet/convert_screen.dart | Convert from or to a stablecoin wallet | matches |
| 3371_1552/3942_262587.png | Convert crypto: Balance:₦22,630 | lib/view/wallet/convert_screen.dart | Convert from or to a stablecoin wallet | matches |
| 3371_1552/3942_262610.png | Convert crypto: Conversion suucessful / Your money has been sent successfully to the r | lib/view/wallet/convert_success_screen.dart | Convert crypto result (typo fixed, N105) | fixed (frame typo corrected (N105)) |
| 3371_1552/3942_249090.png | Wallet: Hi, Ebube | lib/view/home/home_screen.dart | Home wallet cards | matches |
| 3371_1552/3942_249119.png | Wallet:  | lib/view/wallet/wallets_screen.dart | Wallets list (Cash and Stablecoin tabs), request and account created states | matches |
| 3371_1552/3973_162685.png | Wallet:  | lib/view/wallet/wallets_screen.dart | Wallets list (Cash and Stablecoin tabs), request and account created states | matches |
| 3371_1552/3942_249136.png | Wallet:  | lib/view/wallet/wallets_screen.dart | Wallets list (Cash and Stablecoin tabs), request and account created states | matches |
| 3371_1552/3942_249151.png | Wallet: Wallet / Request for USD account / Get paid in USD directly to a dedic | lib/view/wallet/get_account_screen.dart | Request for account sheet | matches |
| 3371_1552/3942_249171.png | Wallet: Select Type | lib/view/wallet/widgets/wallet_sheet_page.dart | Select Type sheet | matches |
| 3371_1552/3942_249183.png | Wallet:  | lib/view/wallet/wallets_screen.dart | Wallets list (Cash and Stablecoin tabs), request and account created states | matches |
| 3371_1552/3973_163728.png | Wallet:  | lib/view/wallet/wallets_screen.dart | Wallets list (Cash and Stablecoin tabs), request and account created states | matches |
| 3371_1552/3942_249215.png | Wallet: Wallet / Verify your account / In order to proceed, we need you to com | lib/view/home/home_screen.dart | Verify your account notice sheet | matches |
| 3371_1552/3942_249234.png | NGN: No transactions / Your transaction will appear here | lib/view/wallet/wallet_detail_screen.dart | NGN wallet detail with actions and empty transactions | matches |
| 3371_1552/3942_249256.png | NGN: NGN Account details | lib/view/wallet/account_details_screen.dart | NGN account details sheet over the wallet detail | matches |
| 3371_1552/3942_249292.png | NGN: NGN Account details | lib/view/wallet/account_details_screen.dart | NGN account details sheet over the wallet detail | matches |
| 3371_1552/3942_249330.png | NGN:  | lib/view/wallet/account_details_screen.dart | NGN account details share and copy states | matches |
| 3371_1552/3942_249356.png | USD: No transactions / Your transaction will appear here | lib/view/wallet/wallet_detail_screen.dart | USD wallet detail with actions and empty transactions | matches |
| 3371_1552/3942_249378.png | USD: No transactions / Your transaction will appear here / USD Account deta | lib/view/wallet/account_details_screen.dart | USD account details sheet over the wallet detail | matches |
| 3371_1552/3942_249418.png | USD: No transactions / Your transaction will appear here / USD Account deta | lib/view/wallet/account_details_screen.dart | USD account details sheet over the wallet detail | matches |
| 3371_1552/3942_249460.png | USD:  | lib/view/wallet/account_details_screen.dart | USD account details share and copy states | matches |
| 3371_1552/3942_249485.png | GBP: No transactions / Your transaction will appear here | lib/view/wallet/wallet_detail_screen.dart | GBP wallet detail with actions and empty transactions | matches |
| 3371_1552/3942_249507.png | GBP: No transactions / Your transaction will appear here / GBP Account deta | lib/view/wallet/account_details_screen.dart | GBP account details sheet over the wallet detail | matches |
| 3371_1552/3942_249546.png | GBP: No transactions / Your transaction will appear here / GBP Account deta | lib/view/wallet/account_details_screen.dart | GBP account details sheet over the wallet detail | matches |
| 3371_1552/3942_249587.png | GBP:  | lib/view/wallet/account_details_screen.dart | GBP account details share and copy states | matches |
| 3371_1552/3942_249612.png | EURO: No transactions / Your transaction will appear here | lib/view/wallet/wallet_detail_screen.dart | EURO wallet detail with actions and empty transactions | matches |
| 3371_1552/3942_249634.png | EURO: No transactions / Your transaction will appear here / EUR Account deta | lib/view/wallet/account_details_screen.dart | EURO account details sheet over the wallet detail | matches |
| 3371_1552/3942_249675.png | EURO: No transactions / Your transaction will appear here / EUR Account deta | lib/view/wallet/account_details_screen.dart | EURO account details sheet over the wallet detail | matches |
| 3371_1552/3942_249718.png | EURO:  | lib/view/wallet/account_details_screen.dart | EURO account details share and copy states | matches |
| 3371_1552/3942_249743.png | USDT: No transactions / Your transaction will appear here | lib/view/wallet/wallet_detail_screen.dart | USDT wallet detail with actions and empty transactions | matches |
| 3371_1552/3942_249765.png | USDT: 7QiZKBMTixnrtgdup6xEz621dWYa9vNzaJ1tT13sDfRw | lib/view/wallet/wallet_address_screen.dart | USDT deposit address with network | matches |
| 3371_1552/3942_249790.png | USDT: 7QiZKBMTixnrtgdup6xEz621dWYa9vNzaJ1tT13sDfRw / Select Network | lib/view/wallet/wallet_address_screen.dart | Select Network sheet (Base and Sui added, N22) | matches |
| 3371_1552/3942_249831.png | USDT: 7QiZKBMTixnrtgdup6xEz621dWYa9vNzaJ1tT13sDfRw | lib/view/wallet/wallet_address_screen.dart | USDT deposit address with network | matches |
| 3371_1552/3942_249858.png | USDT:  | lib/view/wallet/wallet_address_screen.dart | USDT deposit address with network | matches |
| 3371_1552/3942_249883.png | USDT: No transactions / Your transaction will appear here | lib/view/wallet/wallet_detail_screen.dart | USDT wallet detail with actions and empty transactions | matches |
| 3371_1552/3942_249905.png | USDT: 7QiZKBMTixnrtgdup6xEz621dWYa9vNzaJ1tT13sDfRw | lib/view/wallet/wallet_address_screen.dart | USDT deposit address with network | matches |
| 3371_1552/3942_249930.png | USDT: 7QiZKBMTixnrtgdup6xEz621dWYa9vNzaJ1tT13sDfRw / Select Network | lib/view/wallet/wallet_address_screen.dart | Select Network sheet (Base and Sui added, N22) | matches |
| 3371_1552/3942_249971.png | USDT: 7QiZKBMTixnrtgdup6xEz621dWYa9vNzaJ1tT13sDfRw | lib/view/wallet/wallet_address_screen.dart | USDT deposit address with network | matches |
| 3371_1552/3942_249998.png | USDT:  | lib/view/wallet/wallet_address_screen.dart | USDT deposit address with network | matches |
| 3371_1552/3752_60233.png | Withdraw:  | lib/view/wallet/withdraw_screen.dart | Withdraw method sheet | matches |
| 3371_1552/3752_60444.png | Withdraw: Withdraw | lib/view/wallet/withdraw_screen.dart | Withdraw method sheet | matches |
| 3371_1552/3752_60429.png | Withdraw: Select bank account / No bank account / You haven’t added a bank accou | lib/view/wallet/withdraw_screen.dart | Select bank account with the No bank account empty state | matches |
| 3371_1552/3753_62034.png | Withdraw: Add your bank account / Only add account with the full name Ayodeji La | lib/view/wallet/add_bank_account_screen.dart | Add your bank account form | matches |
| 3371_1552/3807_81947.png | Withdraw: Select bank | lib/view/wallet/widgets/bank_picker_sheet.dart | Select bank sheet | matches |
| 3371_1552/3807_82222.png | Withdraw: Add your bank account / Only add account with the full name Ayodeji La | lib/view/wallet/add_bank_account_screen.dart | Add your bank account form | matches |
| 3371_1552/3753_60867.png | Withdraw: Select bank account | lib/view/wallet/withdraw_screen.dart | Saved bank account list | matches |
| 3371_1552/3753_62437.png | Withdraw: Balance: ₦22,630 / Balance:₦22,630 | lib/view/wallet/withdraw_amount_screen.dart | Withdraw amount with To and Arrives rows | matches |
| 3371_1552/3753_62110.png | Withdraw: Transfer successful! / You have withdrawn / 1 / 2 / 3 / 4 / 5 / 6 / 7  | lib/view/wallet/withdraw_success_screen.dart | Withdraw result (sentence completed, N6) | matches |
| 3371_1552/3818_50447.png | Referral: 0 / REFERRED SIGNUPS / No referrals / Invite your friends | lib/view/referral/referral_screen.dart | Referral hero, referred signups and list or empty state | matches |
| 3371_1552/3822_82147.png | Referral:  | lib/view/referral/referral_screen.dart | Referral hero, referred signups and list or empty state | matches |
| 3371_1552/3819_79728.png | Referral: 0 / REFERRED SIGNUPS / No referrals / Invite your friends | lib/view/referral/referral_screen.dart | Referral hero, referred signups and list or empty state | matches |
| 3371_1552/3819_79588.png | Referral: 4 / REFERRED SIGNUPS | lib/view/referral/referral_screen.dart | Referral hero, referred signups and list or empty state | matches |
| 3371_1552/3466_9041.png | Transaction: No transactions / Your transaction will appear here | lib/view/home/transactions_screen.dart | Transactions list with search and filter | matches |
| 3371_1552/3478_16365.png | Transaction: Filters / Currency / Type / Date | lib/view/home/widgets/transaction_filter_sheet.dart | Filters sheet: Currency, Type (All type, Conversion, Withdrawal, Funding), Date, From and To | matches |
| 3371_1552/3478_16217.png | Transaction:  | lib/view/home/widgets/transaction_filter_sheet.dart | Filters sheet: Currency, Type (All type, Conversion, Withdrawal, Funding), Date, From and To | matches |
| 3371_1552/3472_11609.png | Transaction: +₦332,230.10 | lib/view/home/transaction_detail_screen.dart | Transactions summary: Recipient, Exchange rate, Transaction type, Status, Date & Time, Reference, Description | matches |
| 3833_112604/3930_161466.png | To China via bank transfer: Who are you sending to? / Create your account to save your business pr | lib/view/payment/recipient_screen.dart | Recipient list, empty state and list with More sheet | fixed (frame typos corrected (N12)) |
| 3833_112604/3833_112705.png | To China via bank transfer: Select their currency / Create your account to save your business prof | lib/view/payment/payment_currency_screen.dart | Select their currency with search and group titles | fixed (frame typos corrected (N12)) |
| 3833_112604/3930_161850.png | To China via bank transfer: Payment type | lib/view/payment/widgets/payment_sheets.dart | Payment type sheet (Bank Account, Alipay, WeChat) | matches |
| 3833_112604/3833_112817.png | To China via bank transfer: Select their currency / Create your account to save your business prof | lib/view/payment/payment_currency_screen.dart | Select their currency with search and group titles | matches |
| 3833_112604/3833_112881.png | To China via bank transfer: Enter the recipient account details / Create your account to save your | lib/view/payment/recipient_details_screen.dart | Recipient details form for the corridor | matches |
| 3833_112604/3833_113024.png | To China via bank transfer: Amount to Send / Create your account to save your business profile and | lib/view/payment/payment_amount_screen.dart | Amount to Send with balance strip and Insufficient balance error | matches |
| 3833_112604/3833_113136.png | To China via bank transfer: Amount to Send / Create your account to save your business profile and | lib/view/payment/widgets/payment_sheets.dart | Select balance sheet (Cash, Stablecoin) over the amount screen | matches |
| 3833_112604/3833_113183.png | To China via bank transfer: Review Transaction / Create your account to save your business profile | lib/view/payment/payment_review_screen.dart | Review Transaction | matches |
| 3833_112604/3833_113238.png | To China via bank transfer: Enter your PIN to approve transaction / Create your account to save yo | lib/view/payment/payment_pin_screen.dart | PIN to approve the transfer | matches |
| 3833_112604/3833_113355.png | To China via bank transfer: Transfer successful! / Your money has been sent successfully to the re | lib/view/payment/payment_success_screen.dart | Transfer successful result (the Alipay and WeChat frames reuse the PIN template, N38) | matches |
| 3833_112604/3833_113408.png | To China via bank transfer: Transaction failed / We couldn't complete your transfer. Please try ag | lib/view/payment/payment_failed_screen.dart | Transaction failed result with Try again | matches |
| 3833_112604/3930_161128.png | Alipay: Who are you sending to? / Create your account to save your business pr | lib/view/payment/recipient_screen.dart | Recipient list, empty state and list with More sheet | fixed (frame typos corrected (N12)) |
| 3833_112604/3930_162122.png | Alipay: Payment type | lib/view/payment/widgets/payment_sheets.dart | Payment type sheet (Bank Account, Alipay, WeChat) | matches |
| 3833_112604/3833_113561.png | Alipay: Enter the recipient account details / Create your account to save your | lib/view/payment/recipient_details_screen.dart | Recipient details form for the corridor | matches |
| 3833_112604/3833_113620.png | Alipay: Amount to Send / Create your account to save your business profile and | lib/view/payment/payment_amount_screen.dart | Amount to Send with balance strip and Insufficient balance error | matches |
| 3833_112604/3833_113737.png | Alipay: Amount to Send / Create your account to save your business profile and | lib/view/payment/widgets/payment_sheets.dart | Select balance sheet (Cash, Stablecoin) over the amount screen | matches |
| 3833_112604/3833_113784.png | Alipay: Review Transaction / Create your account to save your business profile | lib/view/payment/payment_review_screen.dart | Review Transaction | matches |
| 3833_112604/3833_113839.png | Alipay: Enter your PIN to approve transaction / Create your account to save yo | lib/view/payment/payment_pin_screen.dart | PIN to approve the transfer | matches |
| 3833_112604/3833_113956.png | Alipay: Transaction successful / Create your account to save your business pro | lib/view/payment/payment_success_screen.dart | Transfer successful result (the Alipay and WeChat frames reuse the PIN template, N38) | matches |
| 3833_112604/3930_160790.png | Wechat: Who are you sending to? / Create your account to save your business pr | lib/view/payment/recipient_screen.dart | Recipient list, empty state and list with More sheet | fixed (frame typos corrected (N12)) |
| 3833_112604/3930_162178.png | Wechat: Payment type | lib/view/payment/widgets/payment_sheets.dart | Payment type sheet (Bank Account, Alipay, WeChat) | matches |
| 3833_112604/3833_114115.png | Wechat: Enter the recipient account details / Create your account to save your | lib/view/payment/recipient_details_screen.dart | Recipient details form for the corridor | matches |
| 3833_112604/3833_114174.png | Wechat: Amount to Send / Create your account to save your business profile and | lib/view/payment/payment_amount_screen.dart | Amount to Send with balance strip and Insufficient balance error | matches |
| 3833_112604/3833_114291.png | Wechat: Amount to Send / Create your account to save your business profile and | lib/view/payment/widgets/payment_sheets.dart | Select balance sheet (Cash, Stablecoin) over the amount screen | matches |
| 3833_112604/3833_114338.png | Wechat: Review Transaction / Create your account to save your business profile | lib/view/payment/payment_review_screen.dart | Review Transaction | matches |
| 3833_112604/3833_114393.png | Wechat: Enter your PIN to approve transaction / Create your account to save yo | lib/view/payment/payment_pin_screen.dart | PIN to approve the transfer | matches |
| 3833_112604/3833_114510.png | Wechat: Transaction successful / Create your account to save your business pro | lib/view/payment/payment_success_screen.dart | Transfer successful result (the Alipay and WeChat frames reuse the PIN template, N38) | matches |
| 3833_112604/3833_114585.png | US: Who are you sending to? / Create your account to save your business pr | lib/view/payment/recipient_screen.dart | Recipient list, empty state and list with More sheet | fixed (frame typos corrected (N12)) |
| 3833_112604/3833_114669.png | US: Select their currency / Create your account to save your business prof | lib/view/payment/payment_currency_screen.dart | Select their currency with search and group titles | matches |
| 3833_112604/3833_114733.png | US: Enter the recipient account details / Create your account to save your | lib/view/payment/recipient_details_screen.dart | Recipient details form for the corridor | matches |
| 3833_112604/3833_114768.png | US: Recipient type | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Recipient type (served by the mock catalog, N62) | matches |
| 3833_112604/3833_114779.png | US: Payment type | lib/view/payment/widgets/payment_sheets.dart | Payment type sheet (Bank Account, Alipay, WeChat) | matches |
| 3833_112604/3833_114790.png | US: Bank name | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Bank name (served by the mock catalog, N62) | matches |
| 3833_112604/3833_114801.png | US: Account Type | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Account Type (served by the mock catalog, N62) | matches |
| 3833_112604/3930_158424.png | Euro: Who are you sending to? / Create your account to save your business pr | lib/view/payment/recipient_screen.dart | Recipient list, empty state and list with More sheet | fixed (frame typos corrected (N12)) |
| 3833_112604/3833_114914.png | Euro: Select their currency / Create your account to save your business prof | lib/view/payment/payment_currency_screen.dart | Select their currency with search and group titles | matches |
| 3833_112604/3833_114978.png | Euro: Enter the recipient account details / Create your account to save your | lib/view/payment/recipient_details_screen.dart | Recipient details form for the corridor | matches |
| 3833_112604/3833_115054.png | Euro: Recipient country | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Recipient country (served by the mock catalog, N62) | matches |
| 3833_112604/3833_115088.png | Euro: Recipient type | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Recipient type (served by the mock catalog, N62) | matches |
| 3833_112604/3930_158762.png | South Africa: Who are you sending to? / Create your account to save your business pr | lib/view/payment/recipient_screen.dart | Recipient list, empty state and list with More sheet | fixed (frame typos corrected (N12)) |
| 3833_112604/3833_115202.png | South Africa: Select their currency / Create your account to save your business prof | lib/view/payment/payment_currency_screen.dart | Select their currency with search and group titles | matches |
| 3833_112604/3833_115266.png | South Africa: Enter the recipient account details / Create your account to save your | lib/view/payment/recipient_details_screen.dart | Recipient details form for the corridor | matches |
| 3833_112604/3833_115294.png | South Africa: Account Type | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Account Type (served by the mock catalog, N62) | matches |
| 3833_112604/3930_160114.png | Mobile money for other Africa countries: Who are you sending to? / Create your account to save your business pr | lib/view/payment/recipient_screen.dart | Recipient list, empty state and list with More sheet | fixed (frame typos corrected (N12)) |
| 3833_112604/3833_115392.png | Mobile money for other Africa countries: Enter the recipient account details / Create your account to save your | lib/view/payment/recipient_details_screen.dart | Recipient details form for the corridor | matches |
| 3833_112604/3833_115418.png | Mobile money for other Africa countries: Network | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Network (served by the mock catalog, N62) | matches |
| 3833_112604/3930_160452.png | Ghana (Bank transfer): Who are you sending to? / Create your account to save your business pr | lib/view/payment/recipient_screen.dart | Recipient list, empty state and list with More sheet | fixed (frame typos corrected (N12)) |
| 3833_112604/3833_115518.png | Ghana (Bank transfer): Enter the recipient account details / Create your account to save your | lib/view/payment/recipient_details_screen.dart | Recipient details form for the corridor | matches |
| 3833_112604/3833_115546.png | Ghana (Bank transfer): Account Type | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Account Type (served by the mock catalog, N62) | matches |
| 3833_112604/3930_159100.png | India: Who are you sending to? / Create your account to save your business pr | lib/view/payment/recipient_screen.dart | Recipient list, empty state and list with More sheet | fixed (frame typos corrected (N12)) |
| 3833_112604/3833_115658.png | India: Select their currency / Create your account to save your business prof | lib/view/payment/payment_currency_screen.dart | Select their currency with search and group titles | matches |
| 3833_112604/3833_115722.png | India: Enter the recipient account details / Create your account to save your | lib/view/payment/recipient_details_screen.dart | Recipient details form for the corridor | matches |
| 3833_112604/3833_115752.png | India: Recipient type | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Recipient type (served by the mock catalog, N62) | matches |
| 3833_112604/3833_115763.png | India: Bank name | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Bank name (served by the mock catalog, N62) | matches |
| 3833_112604/3930_159438.png | Hong Kong: Who are you sending to? / Create your account to save your business pr | lib/view/payment/recipient_screen.dart | Recipient list, empty state and list with More sheet | fixed (frame typos corrected (N12)) |
| 3833_112604/3833_115874.png | Hong Kong: Select their currency / Create your account to save your business prof | lib/view/payment/payment_currency_screen.dart | Select their currency with search and group titles | matches |
| 3833_112604/3833_115938.png | Hong Kong: Enter the recipient account details / Create your account to save your | lib/view/payment/recipient_details_screen.dart | Recipient details form for the corridor | matches |
| 3833_112604/3833_115968.png | Hong Kong: Recipient type | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Recipient type (served by the mock catalog, N62) | matches |
| 3833_112604/3833_115979.png | Hong Kong: Bank name | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Bank name (served by the mock catalog, N62) | matches |
| 3833_112604/3930_159776.png | Stablecoin: Who are you sending to? / Create your account to save your business pr | lib/view/payment/recipient_screen.dart | Recipient list, empty state and list with More sheet | fixed (frame typos corrected (N12)) |
| 3833_112604/3833_116091.png | Stablecoin: Select their currency / Create your account to save your business prof | lib/view/payment/payment_currency_screen.dart | Select their currency with search and group titles | matches |
| 3833_112604/3833_116155.png | Stablecoin: Enter the recipient account details / Create your account to save your | lib/view/payment/recipient_details_screen.dart | Recipient details form for the corridor | matches |
| 3833_112604/3833_116179.png | Stablecoin: Network | lib/view/payment/widgets/payment_sheets.dart | Option sheet for Network (served by the mock catalog, N62) | matches |
| 3430_6095/3826_108262.png | Rates: Global / Africa / Asia | lib/view/rates/rates_screen.dart | Rates list with Global, Africa and Asia tabs | matches |
| 3430_6095/3826_107875.png | Rates: Global / Africa / Asia | lib/view/rates/rates_screen.dart | Rates list with Global, Africa and Asia tabs | matches |
| 3430_6095/3826_101130.png | Rates: ¥1 = ₦195 | lib/view/rates/rate_calculator_screen.dart | Rate calculator with the rate line | matches |
| 3430_6095/3826_103694.png | Rates: ¥1 = ₦195 | lib/view/rates/rate_calculator_screen.dart | Rate calculator with the rate line | matches |
| 3430_6095/3826_109147.png | Rates: Send to which currency? / Recent / Global / Africa / Asia | lib/view/rates/widgets/rate_currency_sheet.dart | Send to which currency? sheet with Recent, Global, Africa, Asia | matches |
| 3430_6095/3826_109584.png | Rates: Payouts to Kenya are coming soon / Join the waitlist and we'll tell yo | lib/view/rates/widgets/rate_waitlist_view.dart | Corridor waitlist (Payouts to Kenya are coming soon), input still not drawn (N11) | matches |
