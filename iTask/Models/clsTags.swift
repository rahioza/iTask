//
//  clsProjectMembers.swift
//  iTask
//
//  Created by Intelli on 2019-08-29.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsTags : NSObject
{
    var TagId : Int!
    var TagName : String!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        TagId = json[TagKeys.TagId].intValue
        TagName = json[TagKeys.TagName].stringValue
    }
    
    init(TID : Int, TName : String)
    {
        self.TagId = TID
        self.TagName = TName
    }
}
