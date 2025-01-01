//
//  clsProjectMembers.swift
//  iTask
//
//  Created by Intelli on 2019-08-29.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsProjectMembers : NSObject
{
    var ProjectId : Int!
    var MemberUserId : Int!
    var MemberEmailId : String!
    var HasCreatedProject : Int!
    var IsUploadedOnServer : Int!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        ProjectId = json[ProjectMembersKeys.ProjectId].intValue
        MemberUserId = json[ProjectMembersKeys.MemberUserId].intValue
        MemberEmailId = json[ProjectMembersKeys.MemberEmailId].stringValue
        HasCreatedProject = json[ProjectMembersKeys.HasCreatedProject].intValue
        IsUploadedOnServer = json[ProjectMembersKeys.IsUploadedOnServer].intValue
    }
}
