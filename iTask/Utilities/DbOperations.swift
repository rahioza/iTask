//
//  DbOperations.swift
//  iTask
//
//  Created by Intelli on 2019-08-28.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import FMDB
import SwiftyJSON

class DbOperations : NSObject
{
    static let shared: DbOperations = DbOperations()
    
    let databaseFileName = "iTask.db"
    var pathToDatabase: String!
    var database: FMDatabase!
    
    override init() {
        super.init()
        let documentsDirectory = (NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0] as NSString) as String
        self.pathToDatabase = documentsDirectory.appending("/\(self.databaseFileName)")
        print(self.pathToDatabase!)
       
       // _ = self.createDatabase()
    }
    
    func createDatabase() -> Bool
    {
        var created = false
        if !FileManager.default.fileExists(atPath: pathToDatabase)
        {
            self.database = FMDatabase(path: pathToDatabase!)
            if database != nil {
                // Open the database.
                if database.open() {
                    //database.userVersion = 2
                    let createTblProject = "create table if not exists tblProject (\(ProjectLocalKeys.ProjectId) INTEGER PRIMARY KEY, \(ProjectLocalKeys.ProjectName) text, \(ProjectLocalKeys.ProjectStatus) text, \(ProjectLocalKeys.IsFlagged) INTEGER, \(ProjectLocalKeys.DueDateAndTime) text, \(ProjectLocalKeys.EstimatedDuration) INTEGER, \(ProjectLocalKeys.EstimatedDurationIn) INTEGER, \(ProjectLocalKeys.ProjectType) text, \(ProjectLocalKeys.ProjectNotes) text, \(ProjectLocalKeys.CreatedByUserId) INTEGER, \(ProjectLocalKeys.CreatedOnDateTime) text, \(ProjectLocalKeys.IsUploadedOnServer) INTEGER)"
                    
                    let createProjectMembers = "create table if not exists tblProjectMembers (\(ProjectMembersKeys.ProjectId) INTEGER, \(ProjectMembersKeys.MemberUserId) INTEGER, \(ProjectMembersKeys.MemberEmailId) text, \(ProjectMembersKeys.HasCreatedProject) INTEGER, \(ProjectMembersKeys.IsUploadedOnServer) INTEGER)"
                    
                    let createTasks = "create table if not exists tblTasks (\(TaskKeys.TaskId) INTEGER, \(TaskKeys.TaskName) text, \(TaskKeys.ProjectId) INTEGER, \(TaskKeys.IsFlagged) INTEGER, \(TaskKeys.DueDateAndTime) text, \(TaskKeys.EstimatedDurationIn) INTEGER, \(TaskKeys.EstimatedDurationIn) INTEGER, \(TaskKeys.TaskNotes) text, \(TaskKeys.CreatedByUserId) INTEGER, \(TaskKeys.CreatedOnDateTime) text, \(TaskKeys.AssignedToUserId) INTEGER, \(TaskKeys.AssignedOnDateTime) text, \(TaskKeys.IsTaskCompleted) INTEGER, \(TaskKeys.CompletedOnDateTime) text, \(TaskKeys.IsUploadedOnServer) INTEGER)"
                    
                 //   let createComments = "create table if not exists tblComments (\(CommentsKeys.CommentId) INTEGER, \(CommentsKeys.CommentFor) INTEGER, \(CommentsKeys.CommentForId) INTEGER, \(CommentsKeys.CommentByUserId) INTEGER, \(CommentsKeys.CommentText) text, \(CommentsKeys.CommentedOnDateTime) text, \(CommentsKeys.IsUploadedOnServer) INTEGER)"
                    
                    do {
                        try database.executeUpdate(createTblProject, values: nil)
                        try database.executeUpdate(createProjectMembers, values: nil)
                        try database.executeUpdate(createTasks, values: nil)
                      //  try database.executeUpdate(createComments, values: nil)
                        created = true
                    }
                    catch {
                        print("Could not create table.")
                        print(error.localizedDescription)
                    }
                    database.close()
                }
                else {
                    print("Could not open the database.")
                }
            }
        }
        else
        {
            self.database = FMDatabase(path: pathToDatabase!)
        }
        return created
    }
    
    func insertProjectData(objProject: clsProjectLocalDB) -> Bool
    {
        var isMain : Bool = false
       
       // print("db path is \(self.pathToDatabase!)")
        
        if self.database != nil
        {
            if self.database.open()
            {
                let strQuery = "INSERT OR REPLACE INTO tblProject values (\(objProject.ProjectId!),'\(objProject.ProjectName!)','\(objProject.ProjectStatus!)',\(objProject.IsFlagged!),'\(objProject.DueDateAndTime!)',\(objProject.EstimatedDuration!), \(objProject.EstimatedDurationIn!),'\(objProject.ProjectType!)','\(objProject.ProjectNotes!)',\(objProject.CreatedByUserId!),'\(objProject.CreatedOnDateTime!)',\(objProject.IsUploadedOnServer!));"
                
                if !database.executeStatements(strQuery)
                {
                    print("Failed to insert initial data into the database.")
                    print(database.lastError(), database.lastErrorMessage())
                }
                else
                {
                        isMain = true
                }
                database.close()
            }
        }
        return isMain
    }
    
    func insertProjectMemberData(objProjectMember: clsProjectMembers) -> Bool
    {
        var isMain : Bool = false
        
        //print("db path is \(self.pathToDatabase!)")
        
        if self.database != nil
        {
            if self.database.open()
            {
                let strQuery = "INSERT OR REPLACE INTO tblProjectMembers values (\(objProjectMember.ProjectId!),\(objProjectMember.MemberUserId!),'\(objProjectMember.MemberEmailId!)',\(objProjectMember.HasCreatedProject!),\(objProjectMember.IsUploadedOnServer!));"
                
                if !database.executeStatements(strQuery)
                {
                    print("Failed to insert initial data into the database.")
                    print(database.lastError(), database.lastErrorMessage())
                }
                else
                {
                    isMain = true
                }
                database.close()
            }
        }
        return isMain
    }
    
    func insertTaskData(objTask: clsTask) -> Bool
    {
        var isMain : Bool = false
        
        //print("db path is \(self.pathToDatabase!)")
        
        if self.database != nil && self.database.open()
        {
            let strQuery = "INSERT OR REPLACE INTO tblTasks values (\(objTask.TaskId!),'\(objTask.TaskName!)',\(objTask.ProjectId!),\(objTask.IsFlagged!),'\(objTask.DueDateAndTime!)',\(objTask.EstimatedDuration!), \(objTask.EstimatedDurationIn!),'\(objTask.TaskNotes!)',\(objTask.CreatedByUserId!),'\(objTask.CreatedOnDateTime!)',\(objTask.AssignedToUserId!),'\(objTask.AssignedOnDateTime!)',\(objTask.IsTaskCompleted!),'\(objTask.CompletedOnDateTime!)',\(objTask.IsUploadedOnServer!));"
            
            if !database.executeStatements(strQuery)
            {
                print("Failed to insert initial data into the database.")
                print(database.lastError(), database.lastErrorMessage())
            }
            else
            {
                isMain = true
            }
            database.close()
        }
        return isMain
    }
    
    func selectProjectsList(completionHandler:@escaping (Bool, [clsProjectLocalDB])-> Void) -> Void
    {
        let arr: NSMutableArray = NSMutableArray()
        //var dic: NSMutableDictionary = NSMutableDictionary()
        var tempResult : [clsProjectLocalDB]!
        
         if self.database != nil && self.database.open()
         {
            if let result = self.database.executeQuery("SELECT * FROM tblProject", withArgumentsIn: [])
            {
                while result.next(){
                    arr.add(result.resultDictionary!)
                }
                tempResult = JSON(arr).map { json -> clsProjectLocalDB in
                    clsProjectLocalDB.init(fromJson: json.1)
                }
                completionHandler(true, tempResult)
            }
            else
            {
                print("Failed to insert initial data into the database.")
                print(database.lastError(), database.lastErrorMessage())
                completionHandler(false, tempResult)
            }
            database.close()
        }
        else
        {
            completionHandler(false, tempResult)
        }
    }
    
    func selectTasksList(completionHandler:@escaping (Bool, [clsTask])-> Void) -> Void
    {
        let arr: NSMutableArray = NSMutableArray()
        //var dic: NSMutableDictionary = NSMutableDictionary()
        var tempResult : [clsTask]!
        
        if self.database != nil && self.database.open()
        {
            if let result = self.database.executeQuery("SELECT * FROM tblTasks", withArgumentsIn: [])
            {
                while result.next(){
                    arr.add(result.resultDictionary!)
                }
                tempResult = JSON(arr).map { json -> clsTask in
                    clsTask.init(fromJson: json.1)
                }
                completionHandler(true, tempResult)
            }
            else
            {
                print("Failed to insert initial data into the database.")
                print(database.lastError(), database.lastErrorMessage())
                completionHandler(false, tempResult)
            }
            database.close()
        }
        else
        {
            completionHandler(false, tempResult)
        }
    }
    
}
