//
//  clsProjectTask.swift
//  iTask
//
//  Created by Intelli on 2019-08-29.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsProjectTask : NSObject
{
    var ProjectTaskId : Int!
    var ProjectTaskName : String!
    var Flag : Int!
    var Color : String!
    var Note : String!
    var DueDate : String!
    var DueDateTime : String!
    var Repeat : String!
    var Reminder : String!
    var ParentId : Int!
    var ParentProjectName : String!
    var ParentProjectStatus : Int!
    var Status : Int!
    var Level : Int!
    var Members : String!
    var MemberNames : String!
    var TagsName : String!
    var IsProjectTaskCreator : Int!
    var IsTaskAssignedToMe : Int!
    var ImmediateParentId : Int!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        ProjectTaskId = json[ProjectTaskKeys.ProjectTaskId].intValue
        ProjectTaskName = json[ProjectTaskKeys.ProjectTaskName].stringValue
        Flag = json[ProjectTaskKeys.Flag].intValue
        Color = json[ProjectTaskKeys.Color].stringValue
        Note = json[ProjectTaskKeys.Note].stringValue
        DueDate = json[ProjectTaskKeys.DueDate].stringValue
        DueDateTime = json[ProjectTaskKeys.DueDateTime].stringValue
        Repeat = json[ProjectTaskKeys.Repeat].stringValue
        Reminder = json[ProjectTaskKeys.Reminder].stringValue
        ParentId = json[ProjectTaskKeys.ParentId].intValue
        ParentProjectName = json[ProjectTaskKeys.ParentProjectName].stringValue
        ParentProjectStatus = json[ProjectTaskKeys.ParentProjectStatus].intValue
        Status = json[ProjectTaskKeys.Status].intValue
        Level = json[ProjectTaskKeys.Level].intValue
        Members = json[ProjectTaskKeys.Members].stringValue
        MemberNames = json[ProjectTaskKeys.MemberNames].stringValue
        TagsName = json[ProjectTaskKeys.TagsName].stringValue
        IsProjectTaskCreator = json[ProjectTaskKeys.IsProjectTaskCreator].intValue
        IsTaskAssignedToMe = json[ProjectTaskKeys.IsTaskAssignedToMe].intValue
        ImmediateParentId = json[ProjectTaskKeys.ImmediateParentId].intValue
    }
    
}

