//
//  CommentListTblCell.swift
//  iTask
//
//  Created by Intelli on 2020-01-03.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import PaddingLabel

class AttachmentListTblCell: UITableViewCell {

    @IBOutlet weak var lblUploaderName: UILabel!
    @IBOutlet weak var lblUploadedDate: UILabel!
    @IBOutlet weak var btnImgName: UIButton!
    @IBOutlet weak var btnThumb: UIButton!
    @IBOutlet weak var btnRowClick: UIButton!
    @IBOutlet weak var cns_date_width: NSLayoutConstraint!
    @IBOutlet weak var cns_img_width: NSLayoutConstraint!
    @IBOutlet weak var cns_img_height: NSLayoutConstraint!
    //var LongPressGesture: UILongPressGestureRecognizer!
        
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
//        self.LongPressGesture = UILongPressGestureRecognizer()
//        self.addGestureRecognizer(self.LongPressGesture)
        self.btnThumb.imageView?.contentMode = .scaleAspectFill
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
