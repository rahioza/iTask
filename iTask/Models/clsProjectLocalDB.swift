//
//  clsProjectLocalDB.swift
//  iTask
//
//  Created by Intelli on 2019-08-29.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsProjectLocalDB : NSObject
{
    var ProjectId : Int!
    var ProjectName : String!
    var ProjectStatus : String!
    var IsFlagged : Int!
    var DueDateAndTime : String!
    var EstimatedDuration : Int!
    var EstimatedDurationIn : Int!
    var ProjectType :  String!
    var ProjectNotes :  String!
    var CreatedByUserId : Int!
    var CreatedOnDateTime :  String!
    var IsUploadedOnServer : Int!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        ProjectId = json[ProjectLocalKeys.ProjectId].intValue
        ProjectName = json[ProjectLocalKeys.ProjectName].stringValue
        ProjectStatus = json[ProjectLocalKeys.ProjectStatus].stringValue
        IsFlagged = json[ProjectLocalKeys.IsFlagged].intValue
        DueDateAndTime = json[ProjectLocalKeys.DueDateAndTime].stringValue
        EstimatedDuration = json[ProjectLocalKeys.EstimatedDuration].intValue
        EstimatedDurationIn = json[ProjectLocalKeys.EstimatedDurationIn].intValue
        ProjectType = json[ProjectLocalKeys.ProjectType].stringValue
        ProjectNotes = json[ProjectLocalKeys.ProjectNotes].stringValue
        CreatedByUserId = json[ProjectLocalKeys.CreatedByUserId].intValue
        CreatedOnDateTime = json[ProjectLocalKeys.CreatedOnDateTime].stringValue
        IsUploadedOnServer = json[ProjectLocalKeys.IsUploadedOnServer].intValue
    }
}
