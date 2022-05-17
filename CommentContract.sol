// SPDX-License-Identifier: MIT

pragma solidity 0.8.7;

interface MemberStorage {
    function isMember(address requestedAddress) external view returns (bool);

    function isBlacklisted(address requestedAddress) external view returns (bool);

    function getTimeRegistered(address requestedAddress) external view returns (uint256);
}/**
 * @dev Provides information about the current execution context, including the
 * sender of the transaction and its data. While these are generally available
 * via msg.sender and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual sender (as far as an application
 * is concerned).
 *
 * This contract is only required for intermediate, library-like contracts.
 */
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}
/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an owner) that can be granted exclusive access to
 * specific functions.
 *
 * By default, the owner account will be the one that deploys the contract. This
 * can later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the owner.
 */
abstract contract Ownable is Context {
    address private _owner;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /**
     * @dev Initializes the contract setting the deployer as the initial owner.
     */
    constructor () {
        address msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(address(0), msgSender);
    }

    /**
     * @dev Returns the address of the current owner.
     */
    function owner() public view returns (address) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the owner.
     */
    modifier onlyOwner() {
        require(_owner == _msgSender(), "Ownable: caller is not the owner");
        _;
    }

    /**
     * @dev Leaves the contract without owner. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current owner.
     *
     * NOTE: Renouncing ownership will leave the contract without an owner,
     * thereby removing any functionality that is only available to the owner.
     */
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, address(0));
        _owner = address(0);
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`).
     * Can only be called by the current owner.
     */
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}

contract DecentralizedMessageStorage is Ownable {

    MemberStorage memberPoolContract;

    uint256 public totalComment;

    uint256 public votesPerComment = 2;
    uint256 public reportsPerComment = 5;

    mapping(address => uint256) public Votes;
    mapping(address => mapping(uint256 => CommentStruct)) public CommentStoreStruct;
    mapping(address => uint256) public CommentCount;

    struct CommentStruct {
        uint256 commentID;
        uint256 avatar;
        bool isActive;
        uint256 reports;
        string userName;

        uint256 timeOfMessage;
        uint256 timeEdited;
        address messageSender;

        string messageContent;

        uint256 upVotes;
        uint256 downVotes;
    }


    constructor(address _memberPoolContract) {
        memberPoolContract = MemberStorage(_memberPoolContract);
    }

    function isMemberValid(address requestedAddress) public view returns (bool isIndeed) {
        return memberPoolContract.isMember(requestedAddress);
    }

    function changeVotesReward(uint256 _newCount) public onlyOwner {
        votesPerComment = _newCount;
    }

    function changeReportsCount(uint256 _newAmount) public onlyOwner {
        reportsPerComment = _newAmount;
    }

    /* Only if the member made a comment he is eliagble to vote others aswell

*/
    function postComment(address _project, string memory _username, uint256 _avatar, string memory _messageContent) external {
        require(isMemberValid(msg.sender), "You are not a member");

        CommentStruct memory CommentData = CommentStruct({
        commentID : CommentCount[_project],
        avatar : _avatar,
        isActive : true,
        reports : 0,
        userName : _username,
        timeOfMessage : block.timestamp,
        timeEdited : 0,
        messageSender : msg.sender,
        messageContent : _messageContent,
        upVotes : 0,
        downVotes : 0
        });

        CommentStoreStruct[_project][CommentCount[_project]] = CommentData;
        CommentCount[_project]++;

        Votes[msg.sender] += votesPerComment;
        totalComment++;
    }

    function reportComment(address _project, uint256 _commentID) public{
        require(isMemberValid(msg.sender), "You are not a Member!");
        require(CommentStoreStruct[_project][_commentID].isActive, "Comment dead");
        require(CommentStoreStruct[_project][_commentID].messageSender != msg.sender, "Can't report yourself");

        CommentStoreStruct[_project][_commentID].reports++;

        if(CommentStoreStruct[_project][_commentID].reports > reportsPerComment){
        CommentStoreStruct[_project][_commentID].isActive = false;
        }
    }
    /*
    We have to sent the Address value with web3 which post is getting upvoted.

    If true then we vote up, false is downvote
    */
    function votePost(address _project, uint256 _commentID, bool upOrDown) public returns (bool isVoted){
        require(isMemberValid(msg.sender), "You are not a Member!");
        require(Votes[msg.sender] > 0, "No votes left");
        require(CommentStoreStruct[_project][_commentID].isActive, "Comment dead");
        require(CommentStoreStruct[_project][_commentID].messageSender != msg.sender, "Can't vote yourself");

        //Reduce the Voting Power of the user
        Votes[msg.sender]--;

        if (upOrDown) {
            CommentStoreStruct[_project][_commentID].upVotes++;
            return true;
        }
        CommentStoreStruct[_project][_commentID].downVotes++;
        return false;
    }

    //If you edit your comment, your Votes are getting reseted
    function editComment(address _project, uint256 _commentID, string memory _messageContent) external {
        require(isMemberValid(msg.sender), "You are not a member");
        require(CommentStoreStruct[_project][_commentID].isActive, "Comment dead");
        require(CommentStoreStruct[_project][_commentID].messageSender == msg.sender, "You are not the owner");

        CommentStoreStruct[_project][_commentID].messageContent = _messageContent;
        CommentStoreStruct[_project][_commentID].timeEdited = block.timestamp;
    }

    function ModerateComment(address _project, uint256 _commentID, bool _state)external onlyOwner{
        CommentStoreStruct[_project][_commentID].isActive = _state;
    }


    receive() external payable {
        revert ();
    }
}
