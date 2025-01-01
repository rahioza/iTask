//
//  clsInteractedMembers.swift
//  iTask
//
//  Created by Intelli on 2020-05-21.
//  Copyright © 2020 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsInteractedMembers : NSObject
{
    var Id : Int!
    var Name : String!
    var Email: String!
    var IsSelected = 0
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        Id = json[InteractedMemberKeys.Id].intValue
        Name = json[InteractedMemberKeys.Name].stringValue
        Email = json[InteractedMemberKeys.Email].stringValue
    }
}

