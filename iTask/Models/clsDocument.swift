//
//  clsDocument.swift
//  iTask
//
//  Created by Intelli on 2020-01-03.
//  Copyright © 2020 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsDocument : NSObject
{
    var DocId : Int!
    var DocName : String!
    var DocSize : Int!
    var DocType : String!
    var DocURL : String!
    var DocThumb : String!
    var DocUploadedBy : Int!
    var DocUploadedByName : String!
    var DpcUploadedTime : String!
    var OnlyDocOriginalName : String!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        
        DocId = json[DocumentKeys.DocId].intValue
        DocName = json[DocumentKeys.DocName].stringValue
        DocSize = json[DocumentKeys.DocSize].intValue
        DocType = json[DocumentKeys.DocType].stringValue
        DocURL = json[DocumentKeys.DocURL].stringValue
        DocThumb = json[DocumentKeys.DocThumb].stringValue
        DocUploadedBy = json[DocumentKeys.DocUploadedBy].intValue
        DocUploadedByName = json[DocumentKeys.DocUploadedByName].stringValue
        DpcUploadedTime = json[DocumentKeys.DpcUploadedTime].stringValue
        let ar = self.DocName!.components(separatedBy: "iT@sk$")
        OnlyDocOriginalName = (ar.count > 1) ? ar[1] :ar[0]
    }
}


