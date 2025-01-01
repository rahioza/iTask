//
//  DashBoardTblCell.swift
//  iTask
//
//  Created by Intelli on 2019-09-16.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class DashBoardTblCell: UITableViewCell {
    
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblCount: UILabel!
    @IBOutlet weak var imgIcon: UIImageView!
    @IBOutlet weak var btnPlus: UIButton!
    @IBOutlet weak var btnRightArrow: UIButton!
    @IBOutlet weak var btnDownArrow: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
