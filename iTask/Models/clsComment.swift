//
//  clsComment.swift
//  iTask
//
//  Created by Intelli on 2019-09-03.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsComment : NSObject
{
    var CommentId : Int!
    var CommentText : String!
    var CommentParentId : Int!
    var CommentLevel : Int!
    var DocumentName : String!
    var DocumentSize : Int!
    var DocumentType : String!
    var DocumentURL : String!
    var CommentBy : String!
    var CommentDateTime : String!
    var DocumentThumbURL : String!
    var CommentByUserId : Int!
    var ProjectTaskType : String!
    var ProjectTaskName : String!
    var ProjectTaskId : Int!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        CommentId = json[CommentsKeys.CommentId].intValue
        CommentText = json[CommentsKeys.CommentText].stringValue
        CommentParentId = json[CommentsKeys.CommentParentId].intValue
        CommentLevel = json[CommentsKeys.CommentLevel].intValue
        DocumentName = json[CommentsKeys.DocumentName].stringValue
        DocumentSize = json[CommentsKeys.DocumentSize].intValue
        DocumentType = json[CommentsKeys.DocumentType].stringValue
        DocumentURL = json[CommentsKeys.DocumentURL].stringValue
        DocumentThumbURL = json[CommentsKeys.DocumentThumbURL].stringValue
        CommentBy = json[CommentsKeys.CommentBy].stringValue
        CommentDateTime = json[CommentsKeys.CommentDateTime].stringValue
        CommentByUserId = json[CommentsKeys.CommentByUserId].intValue
        ProjectTaskType = json[CommentsKeys.ProjectTaskType].stringValue
        ProjectTaskName = json[CommentsKeys.ProjectTaskName].stringValue
        ProjectTaskId = json[CommentsKeys.ProjectTaskId].intValue
    }
}
