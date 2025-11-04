// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/access/Ownable.sol";

contract SocialMedia is Ownable {
    struct Post {
        uint256 id;
        address author;
        string content;
        uint256 timestamp;
        uint256 likes;
        uint256 shares;
        bool isDeleted;
        string[] tags;
    }

    struct User {
        address userAddress;
        string username;
        string bio;
        uint256 followers;
        uint256 following;
        bool isRegistered;
        uint256 reputation;
    }

    struct Comment {
        uint256 id;
        uint256 postId;
        address author;
        string content;
        uint256 timestamp;
        uint256 likes;
    }

    mapping(uint256 => Post) public posts;
    mapping(address => User) public users;
    mapping(uint256 => Comment) public comments;
    mapping(address => uint256[]) public userPosts;
    mapping(address => uint256[]) public userComments;
    mapping(address => mapping(address => bool)) public following;
    
    uint256 public postCount;
    uint256 public commentCount;
    uint256 public constant REPUTATION_PER_LIKE = 1;
    uint256 public constant REPUTATION_PER_SHARE = 2;

    event UserRegistered(address indexed user, string username);
    event PostCreated(uint256 indexed postId, address indexed author, string content);
    event PostLiked(uint256 indexed postId, address indexed liker);
    event PostShared(uint256 indexed postId, address indexed sharer);
    event CommentAdded(uint256 indexed commentId, uint256 indexed postId, address indexed author);

    constructor() Ownable(msg.sender) {}

    function registerUser(string memory username, string memory bio) external {
        require(!users[msg.sender].isRegistered, "Already registered");
        require(bytes(username).length > 0, "Username required");

        users[msg.sender] = User({
            userAddress: msg.sender,
            username: username,
            bio: bio,
            followers: 0,
            following: 0,
            isRegistered: true,
            reputation: 0
        });

        emit UserRegistered(msg.sender, username);
    }

    function createPost(string memory content, string[] memory tags) external {
        require(users[msg.sender].isRegistered, "User not registered");
        require(bytes(content).length > 0, "Content required");

        postCount++;
        posts[postCount] = Post({
            id: postCount,
            author: msg.sender,
            content: content,
            timestamp: block.timestamp,
            likes: 0,
            shares: 0,
            isDeleted: false,
            tags: tags
        });

        userPosts[msg.sender].push(postCount);

        emit PostCreated(postCount, msg.sender, content);
    }

    function likePost(uint256 postId) external {
        require(posts[postId].id > 0, "Post does not exist");
        require(!posts[postId].isDeleted, "Post deleted");
        require(users[msg.sender].isRegistered, "User not registered");

        posts[postId].likes++;
        users[posts[postId].author].reputation += REPUTATION_PER_LIKE;

        emit PostLiked(postId, msg.sender);
    }

    function sharePost(uint256 postId) external {
        require(posts[postId].id > 0, "Post does not exist");
        require(!posts[postId].isDeleted, "Post deleted");
        require(users[msg.sender].isRegistered, "User not registered");

        posts[postId].shares++;
        users[posts[postId].author].reputation += REPUTATION_PER_SHARE;

        emit PostShared(postId, msg.sender);
    }

    function addComment(uint256 postId, string memory content) external {
        require(posts[postId].id > 0, "Post does not exist");
        require(!posts[postId].isDeleted, "Post deleted");
        require(users[msg.sender].isRegistered, "User not registered");
        require(bytes(content).length > 0, "Content required");

        commentCount++;
        comments[commentCount] = Comment({
            id: commentCount,
            postId: postId,
            author: msg.sender,
            content: content,
            timestamp: block.timestamp,
            likes: 0
        });

        userComments[msg.sender].push(commentCount);

        emit CommentAdded(commentCount, postId, msg.sender);
    }

    function followUser(address userToFollow) external {
        require(users[msg.sender].isRegistered, "User not registered");
        require(users[userToFollow].isRegistered, "User to follow not registered");
        require(userToFollow != msg.sender, "Cannot follow yourself");
        require(!following[msg.sender][userToFollow], "Already following");

        following[msg.sender][userToFollow] = true;
        users[msg.sender].following++;
        users[userToFollow].followers++;
    }

    function unfollowUser(address userToUnfollow) external {
        require(following[msg.sender][userToUnfollow], "Not following");

        following[msg.sender][userToUnfollow] = false;
        users[msg.sender].following--;
        users[userToUnfollow].followers--;
    }

    function deletePost(uint256 postId) external {
        require(posts[postId].author == msg.sender, "Not the author");
        require(!posts[postId].isDeleted, "Already deleted");

        posts[postId].isDeleted = true;
    }

    function getPost(uint256 postId) external view returns (
        uint256 id,
        address author,
        string memory content,
        uint256 timestamp,
        uint256 likes,
        uint256 shares,
        bool isDeleted,
        string[] memory tags
    ) {
        Post storage post = posts[postId];
        return (
            post.id,
            post.author,
            post.content,
            post.timestamp,
            post.likes,
            post.shares,
            post.isDeleted,
            post.tags
        );
    }

    function getUser(address user) external view returns (
        address userAddress,
        string memory username,
        string memory bio,
        uint256 followers,
        uint256 following,
        bool isRegistered,
        uint256 reputation
    ) {
        User storage u = users[user];
        return (
            u.userAddress,
            u.username,
            u.bio,
            u.followers,
            u.following,
            u.isRegistered,
            u.reputation
        );
    }

    function getComment(uint256 commentId) external view returns (
        uint256 id,
        uint256 postId,
        address author,
        string memory content,
        uint256 timestamp,
        uint256 likes
    ) {
        Comment storage comment = comments[commentId];
        return (
            comment.id,
            comment.postId,
            comment.author,
            comment.content,
            comment.timestamp,
            comment.likes
        );
    }

    function getUserPosts(address user) external view returns (uint256[] memory) {
        return userPosts[user];
    }

    function getUserComments(address user) external view returns (uint256[] memory) {
        return userComments[user];
    }

    function getTotalPosts() external view returns (uint256) {
        return postCount;
    }

    function getTotalComments() external view returns (uint256) {
        return commentCount;
    }

    function isFollowing(address follower, address following) external view returns (bool) {
        return following[follower][following];
    }
}
