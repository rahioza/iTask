//
//  ClsNotificationOption.swift
//  iTask
//
//  Created by Intelli on 2020-02-04.
//  Copyright © 2020 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsNotificationOption : NSObject
{
    var OptionTitle : String!
    var EmailValue : Int!
    var PushValue : Int!
    var KeyValue : String!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        OptionTitle = json[NotificationOptionKeys.OptionTitle].stringValue
        EmailValue = json[NotificationOptionKeys.EmailValue].intValue
        PushValue = json[NotificationOptionKeys.PushValue].intValue
        KeyValue = json[NotificationOptionKeys.KeyValue].stringValue
    }
    
//    init(Title : String, EmailVal : Int, PushVal : Int)
//    {
//        self.OptionTitle = Title
//        self.EmailValue = EmailVal
//        self.PushValue = PushVal
//    }
}
