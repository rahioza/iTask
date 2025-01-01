//
//  ProjectsListTblCell.swift
//  iTask
//
//  Created by Intelli on 2019-09-17.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class AddTaskProjectsListingTblCell: UITableViewCell {

    @IBOutlet weak var vwProjectIcon: UIView!
    @IBOutlet weak var lblTitle: UILabel!
    
    @IBOutlet weak var cns_prjIcon_left: NSLayoutConstraint!
    @IBOutlet weak var cns_prjTitle_left: NSLayoutConstraint!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.vwProjectIcon.layer.cornerRadius = self.vwProjectIcon.frame.size.width/2
        
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
