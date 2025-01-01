//
//  clsProjectMembers.swift
//  iTask
//
//  Created by Intelli on 2019-08-29.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsProject : NSObject
{
    var ProjectId : Int!
    var ProjectName : String!
    var ProjectLevel : Int!
    var ActualProjectLevel : Int!
    var NoOfTasks : Int!
    var ChildProjects : [clsProject] = []
    var ProjectColor : String!
    var ExpandedStatus : Int = 0
    var IsProjectCreator : Int = 0
    var ParentId : Int!
    var IsOverdue : Int!
    var ProjectStatus : Int!
    
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        ProjectId = json[ProjectKeys.ProjectId].intValue
        ProjectName = json[ProjectKeys.ProjectName].stringValue
        ProjectLevel = json[ProjectKeys.ProjectLevel].intValue
        ActualProjectLevel = json[ProjectKeys.ActualProjectLevel].intValue
        NoOfTasks = json[ProjectKeys.NoOfTasks].intValue
        ChildProjects = json[ProjectKeys.ChildProjects].arrayValue.compactMap(clsProject.init)
        ProjectColor = json[ProjectKeys.ProjectColor].stringValue
        IsProjectCreator = json[ProjectKeys.IsProjectCreator].intValue
        ParentId = json[ProjectKeys.ParentId].intValue
        IsOverdue = json[ProjectKeys.IsOverdue].intValue
        ProjectStatus = json[ProjectKeys.ProjectStatus].intValue
    }
}
