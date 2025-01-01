//
//  clsTask.swift
//  iTask
//
//  Created by Intelli on 2019-08-29.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsTask : NSObject
{
    var TaskId : Int!
    var TaskName : String!
    var ProjectId : Int!
    var IsFlagged : Int!
    var DueDateAndTime : String!
    var EstimatedDuration : Int!
    var EstimatedDurationIn : Int!
    var TaskNotes :  String!
    var CreatedByUserId :  Int!
    var CreatedOnDateTime : String!
    var AssignedToUserId :  Int!
    var AssignedOnDateTime :  String!
    var IsTaskCompleted :  Int!
    var CompletedOnDateTime :  String!
    var IsUploadedOnServer : Int!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        TaskId = json[TaskKeys.TaskId].intValue
        TaskName = json[TaskKeys.TaskName].stringValue
        ProjectId = json[TaskKeys.ProjectId].intValue
        IsFlagged = json[TaskKeys.IsFlagged].intValue
        DueDateAndTime = json[TaskKeys.DueDateAndTime].stringValue
        EstimatedDuration = json[TaskKeys.EstimatedDuration].intValue
        EstimatedDurationIn = json[TaskKeys.EstimatedDurationIn].intValue
        TaskNotes = json[TaskKeys.TaskNotes].stringValue
        CreatedByUserId = json[TaskKeys.CreatedByUserId].intValue
        CreatedOnDateTime = json[TaskKeys.CreatedOnDateTime].stringValue
        AssignedToUserId = json[TaskKeys.AssignedToUserId].intValue
        AssignedOnDateTime = json[TaskKeys.AssignedOnDateTime].stringValue
        IsTaskCompleted = json[TaskKeys.IsTaskCompleted].intValue
        CompletedOnDateTime = json[TaskKeys.CompletedOnDateTime].stringValue
        IsUploadedOnServer = json[TaskKeys.IsUploadedOnServer].intValue
    }
}
