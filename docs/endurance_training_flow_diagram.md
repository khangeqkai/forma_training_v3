```mermaid
flowchart TD
    Start([Start Endurance Training]) --> Init[Initialize Session]
    Init --> SetHand{Target Hands?}
    
    SetHand -->|Left Only| LeftHand[Set Hand: Left]
    SetHand -->|Right Only| RightHand[Set Hand: Right]
    SetHand -->|Both| BothHands[Set Hand: Right<br/>Start with Right]
    
    LeftHand --> Pull
    RightHand --> Pull
    BothHands --> Pull
    
    Pull[Show PULL Message] --> UserPulls{User Pulls?}
    UserPulls -->|No| Pull
    UserPulls -->|Yes<br/>Force > Threshold| InZone{In Target Zone?}
    
    InZone -->|No| Pull
    InZone -->|Yes| StartHold[Start Hold Timer]
    
    StartHold --> Hold[Show HOLD Countdown]
    Hold --> CheckZone{Still in Zone?}
    
    CheckZone -->|Yes| HoldProgress{Timer Done?}
    CheckZone -->|No| GracePeriod[Start Grace Period<br/>3 seconds]
    
    HoldProgress -->|No| Hold
    HoldProgress -->|Yes| ShowDown[Show DOWN Message]
    
    GracePeriod --> GraceCheck{Back in Zone?}
    GraceCheck -->|Yes<br/>Within Grace| ResumeHold[Resume Hold Timer]
    GraceCheck -->|No<br/>Grace Expired| FailedRep[Rep Failed]
    
    ResumeHold --> Hold
    
    FailedRep --> CheckRelease{User Released?}
    CheckRelease -->|No<br/>Still Pulling| ShowDownFail[Show DOWN Message<br/>Red Background]
    CheckRelease -->|Yes<br/>Force < 1kg| SkipRep[Skip Failed Rep<br/>Advance Counter]
    
    ShowDownFail --> WaitRelease{User Released?}
    WaitRelease -->|No| ShowDownFail
    WaitRelease -->|Yes| CompleteRep
    
    ShowDown --> WaitDown{User Released?}
    WaitDown -->|No| ShowDown
    WaitDown -->|Yes| CompleteRep[Complete Rep<br/>Advance Counter]
    
    SkipRep --> CheckProgress
    CompleteRep --> CheckProgress{Check Progress}
    
    CheckProgress --> SetCheck{End of Set?}
    SetCheck -->|No| RestRep{Rest Between Reps?}
    SetCheck -->|Yes| AllSets{All Sets Done?}
    
    RestRep -->|Duration = 0| NextRep
    RestRep -->|Duration > 0| RestBetweenReps[Show Rest Timer<br/>Between Reps]
    RestBetweenReps --> RestDone1{Rest Done?}
    RestDone1 -->|No| RestBetweenReps
    RestDone1 -->|Yes| NextRep
    
    AllSets -->|No| RestSet[Show Rest Timer<br/>Between Sets]
    AllSets -->|Yes| Complete[Training Complete]
    
    RestSet --> RestDone2{Rest Done?}
    RestDone2 -->|No| RestSet
    RestDone2 -->|Yes| NextSet[Move to Next Set<br/>Reset Rep to 1]
    
    NextRep[Next Rep] --> HandSwitch{Both Hands Mode?}
    HandSwitch -->|No| Pull
    HandSwitch -->|Yes| SwitchHand{Switch Hand?}
    SwitchHand -->|No<br/>Same Hand| Pull
    SwitchHand -->|Yes<br/>After Set| ChangeHand[Switch L↔R]
    ChangeHand --> Pull
    
    NextSet --> HandSwitch
    
    Complete --> End([End Training])
```