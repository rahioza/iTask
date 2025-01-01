//
//  clsNotification.swift
//  iTask
//
//  Created by Intelli on 2020-02-03.
//  Copyright © 2020 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsNotification : NSObject
{
    var keyNotificaitonId : Int!
    var keyUserPicUrl : String!
    var keyNotificationTitle : String!
    var keyNotificationType : String!
    var keyNotificationIsRead : Int!
    var keyNotificationTime : String!
    var keyNotificationDetails : String!
    var keyProjectTaskId : Int!
    var keyProjectTaskName : String!
    var keyType : String!
    var keyProjectStatus : Int!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        
        keyNotificaitonId = json[NotificationKeys.keyNotificaitonId].intValue
        keyUserPicUrl = json[NotificationKeys.keyUserPicUrl].stringValue
        keyNotificationTitle = json[NotificationKeys.keyNotificationTitle].stringValue
        keyNotificationType = json[NotificationKeys.keyNotificationType].stringValue
        keyNotificationIsRead = json[NotificationKeys.keyNotificationIsRead].intValue
        keyNotificationTime = json[NotificationKeys.keyNotificationTime].stringValue
        keyNotificationDetails  = json[NotificationKeys.keyNotificationDetails].stringValue
        keyProjectTaskId = json[NotificationKeys.keyProjectTaskId].intValue
        keyProjectTaskName = json[NotificationKeys.keyProjectTaskName].stringValue
        keyType = json[NotificationKeys.keyType].stringValue
        keyProjectStatus = json[NotificationKeys.keyProjectStatus].intValue
    }
}

