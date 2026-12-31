//
//  ViewController.swift
//  PrototypeKeyFeature
//
//  Created by mac-admin on 3/22/16.
//  Copyright © 2016 Vints. All rights reserved.
//

import UIKit



class ViewController: UIViewController {
    
    let kClientID = "595ff16788c34cb2b9f8252668e55406"
    let kCallbackURL = "prototypekeyfeature://returnafterlogin"
    let kTokenSwapURL = ""
    let kTokenRefreshServiceURL = ""
    
    var session: SPTSession? {
        if let sessionObj: AnyObject = NSUserDefaults.standardUserDefaults().objectForKey("SpotifySession") {
            let sessionDataObject = sessionObj as! NSData
            let session = NSKeyedUnarchiver.unarchiveObjectWithData(sessionDataObject) as? SPTSession
            return session
        }
        return nil
    }
    var player: SPTAudioStreamingController?
    
    @IBOutlet weak var loginButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
       // SPTPlaylistList.playlistsForUserWithSession(session, callback: )
        
    }
    
    override func viewWillAppear(animated: Bool) {
        super.viewWillAppear(true)
        loginButton.hidden = true
        NSNotificationCenter.defaultCenter().addObserver(self, selector: #selector(ViewController.updateAfterFirstLogin), name: "loginSuccesful", object: nil)
        
        let userDefaults = NSUserDefaults.standardUserDefaults()
        
        if let session = session { // session available
            if !session.isValid() {
                SPTAuth.defaultInstance().renewSession(session, callback: { (error: NSError! , renewedSession: SPTSession! ) -> Void in
                    if error == nil {
                        let sessionData = NSKeyedArchiver.archivedDataWithRootObject(session)
                        userDefaults.setObject(sessionData, forKey: "SpotifySession")
                        userDefaults.synchronize()
                        self.playUsingSession(renewedSession)
                    } else {
                        print("error refreshing session")
                    }
                })
            } else {
                print("session valid")
                playUsingSession(session)
            }
            
        } else {
            loginButton.hidden = false
        }

    }
    
    func updateAfterFirstLogin () {
        loginButton.hidden = true
        if let session = session {
            playUsingSession(session)
        }
    }
    
    func playUsingSession(sessionObj: SPTSession) {
        if player == nil {
            player = SPTAudioStreamingController(clientId: kClientID)
        }
        
        player?.loginWithSession(sessionObj, callback: { (error: NSError!) -> Void in
            if error != nil {
                print("enabling playback got error \(error)")
                return
            }
            self.player?.playURI(NSURL(string:  "spotify:track:4KacUpvbA3Mfo05gttTjhN"), callback: { (error: NSError!) in
                if error != nil {
                    print("starting playback got error")
                }
                })
            
            
//            SPTRequest.requestItemAtURI(NSURL(string: "spotify:track:4KacUpvbA3Mfo05gttTjhN" ), withSession: sessionObj, callback: { (error: NSError!, track: AnyObject!) -> Void in
//                if error != nil {
//                 print("track error")
//                    return
//                }
//                
//                
//                let track = track as! SPTTrack
//                
//                self.player?.playTrackProvider(track, callback: nil)
//                
//                
//                
//                if var numberOfTimesPlayed = NSUserDefaults.standardUserDefaults().valueForKey(track.identifier) as? Int {
//                    numberOfTimesPlayed += 1
//                    NSUserDefaults.standardUserDefaults().setValue(numberOfTimesPlayed, forKey: track.identifier)
//                }
//            })
        })
        
    }
    
    @IBAction func loginButtonTapped(sender: AnyObject) {
        let SPTAuthDefault = SPTAuth.defaultInstance()
        SPTAuthDefault.clientID = kClientID
        SPTAuthDefault.redirectURL = NSURL(string: kCallbackURL)!
        SPTAuthDefault.requestedScopes = [SPTAuthStreamingScope]
        let auth = SPTAuthDefault.loginURL
        UIApplication.sharedApplication().openURL(auth)
        
        //let loginURL = auth.loginURLForClientId(kClientID, declaredRedirectURL: NSURL(string: kCallbackURL), scopes: [SPTAuthStreamingScope])
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    
}

