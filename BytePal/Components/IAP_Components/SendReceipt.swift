//
//  SendReceipt.swift
//  BytePal
//
//  Created by Paul Ngouchet on 9/1/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//
import Foundation
import AVFoundation
import Alamofire

class Receipt {
    
    static func sendReceipt(userID:String,
                            productID:String,
                            receiptUrl:String,
                            originalTransactionId:String,
                            purchaseDateMs:String,
                            expiresDateMs:String,
                            latestReceipt:String,
                            webOrderLineItemId:String,
                            isSubscribed:Bool,
                            willAutoRenew:Bool){
        
        //      Define header of POST Request
        let urlRequest =  "\(API_HOSTNAME)/save_receipt"
        //Define body of POST Request
        
        let parameters : Parameters = [
            "user_id": userID,
            "original_transaction_id":originalTransactionId,
            "expires_date_ms":expiresDateMs,
            "latest_receipt": latestReceipt,
            "is_subscribed": isSubscribed ? "True" : "False",
            "will_auto_renew": willAutoRenew ? "True" : "False",
            "web_order_line_item_id":webOrderLineItemId,
            "purchase_date_ms":purchaseDateMs,
            "product_id": productID,
            "receipt_url":receiptUrl
        ]
        

        let headers: HTTPHeaders = [
                   "Accept": "application/json"
               ]
        
        AF.request(urlRequest,
                   method: .post,
                   parameters: parameters,
                   encoding: JSONEncoding.default,
                   headers: headers
                  )
            .responseString  { response in
                // The user_id and the receipt are not printed, the logs can be read from a computer
                print("save_receipt status: \(String(describing: response.response?.statusCode))")
            
        }
        
    }
    
}

