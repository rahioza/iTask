//
//  clsProjectMembers.swift
//  iTask
//
//  Created by Intelli on 2019-08-29.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsTasks_SubProjectsList : NSObject
{
    var ProjectTaskId : Int!
    var ProjectTaskName : String!
    var ProjectTaskFlag : Int!
    var DueDate : String!
    var TagsName : String!
    var PrarentProjectId : Int!
    var ProjectName : String!
    var ProjectColor : String!
    var ProjectStatus : Int!
    var CommentCount : Int!
    var DocumentCount : Int!
    var ProjectTaskType : String!
    var isEditExpanded : Int = 0
    var IsProjectTaskCreator : Int!
    var IsTaskAssignedToMe : Int!
    var OriginalDueDate : String!
    var OriginalDueDateTime : String!
    var Reminder : String!
    var Repeat : String!
    var ProjectTaskLevel : Int!
    var IsOverdue : Int!
    var ProjectTaskStatus : Int!
    var CreatorName : String!
    var MemberNames : String!
    var MemberEmails : String!
    var ExpandedStatus : Int = 0
    var ChildProjects : [clsTasks_SubProjectsList] = []
    var MaxChildLevel : Int = 0
    var BaseParentId : Int = 0
    var BaseParentLevel : Int = 0
    var AllParentIds : String = ""
    var Order : Int = 0
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        ProjectTaskId = json[TasksSubProjectsListKeys.ProjectTaskId].intValue
        ProjectTaskName = json[TasksSubProjectsListKeys.ProjectTaskName].stringValue
        ProjectTaskFlag = json[TasksSubProjectsListKeys.ProjectTaskFlag].intValue
        DueDate = json[TasksSubProjectsListKeys.DueDate].stringValue
        TagsName = json[TasksSubProjectsListKeys.TagsName].stringValue
        ProjectName = json[TasksSubProjectsListKeys.ProjectName].stringValue
        ProjectColor = json[TasksSubProjectsListKeys.ProjectColor].stringValue
        ProjectStatus = json[TasksSubProjectsListKeys.ProjectStatus].intValue
        PrarentProjectId = json[TasksSubProjectsListKeys.PrarentProjectId].intValue
        CommentCount = json[TasksSubProjectsListKeys.CommentCount].intValue
        DocumentCount = json[TasksSubProjectsListKeys.DocumentCount].intValue
        ProjectTaskType = json[TasksSubProjectsListKeys.ProjectTaskType].stringValue
        IsProjectTaskCreator = json[TasksSubProjectsListKeys.IsProjectTaskCreator].intValue
        IsTaskAssignedToMe = json[TasksSubProjectsListKeys.IsTaskAssignedToMe].intValue
        OriginalDueDate = json[TasksSubProjectsListKeys.OriginalDueDate].stringValue
        OriginalDueDateTime = json[TasksSubProjectsListKeys.OriginalDueDateTime].stringValue
        Reminder = json[TasksSubProjectsListKeys.Reminder].stringValue
        Repeat = json[TasksSubProjectsListKeys.Repeat].stringValue
        ProjectTaskLevel = json[TasksSubProjectsListKeys.ProjectTaskLevel].intValue
        IsOverdue = json[TasksSubProjectsListKeys.IsOverdue].intValue
        ProjectTaskStatus = json[TasksSubProjectsListKeys.ProjectTaskStatus].intValue
        CreatorName = json[TasksSubProjectsListKeys.CreatorName].stringValue
        MemberNames = json[TasksSubProjectsListKeys.MemberNames].stringValue
        MemberEmails = json[TasksSubProjectsListKeys.MemberEmails].stringValue
        ChildProjects = json[TasksSubProjectsListKeys.Childs].arrayValue.compactMap(clsTasks_SubProjectsList.init)
        MaxChildLevel = json[TasksSubProjectsListKeys.MaxChildLevel].intValue
            //(self.ChildProjects.count > 0) ? 1 : 0
        BaseParentId = json[TasksSubProjectsListKeys.BaseParentId].intValue
        BaseParentLevel = json[TasksSubProjectsListKeys.BaseParentLevel].intValue
        Order = json[TasksSubProjectsListKeys.Order].intValue
    }
}

