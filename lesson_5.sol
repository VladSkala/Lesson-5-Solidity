// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SimpleCounter {
    uint256 public value;

    function increment() public {
        value += 1;
    }

    function decrement() public {
        require(value > 0, "Counter cannot be negative");
        value -= 1;
    }

    function currentValue() public view returns (uint256) {
        return value;
    }
}

contract TaskManager {
    struct Task {
        string description;
        bool active;
    }

    Task[] public taskList;

    function createTask(string memory description) public {
        taskList.push(Task({
            description: description,
            active: true
        }));
    }

    function removeTask(uint256 index) public {
        require(index < taskList.length, "Invalid task index");
        taskList[index].active = false;
    }

    function getTasks() public view returns (Task[] memory) {
        return taskList;
    }
}

contract Shop {
    address public seller;

    struct Item {
        string name;
        uint256 price;
        bool purchased;
    }

    Item[] public items;

    constructor() {
        seller = msg.sender;
    }

    function createItem(string memory name, uint256 price) public {
        require(msg.sender == seller, "Only seller can add items");
        items.push(Item(name, price, false));
    }

    function purchaseItem(uint256 index) public payable {
        require(index < items.length, "Invalid item index");
        require(!items[index].purchased, "Item already purchased");
        require(msg.value == items[index].price, "Incorrect payment");

        items[index].purchased = true;
        payable(seller).transfer(msg.value);
    }

    function getItems() public view returns (Item[] memory) {
        return items;
    }
}

contract Election {
    string[] public nominees;
    uint256[] public voteCount;
    mapping(address => bool) public alreadyVoted;

    function addNominee(string memory name) public {
        nominees.push(name);
        voteCount.push(0);
    }

    function castVote(uint256 nomineeIndex) public {
        require(nomineeIndex < nominees.length, "Invalid nominee");
        require(!alreadyVoted[msg.sender], "Address has already voted");

        voteCount[nomineeIndex]++;
        alreadyVoted[msg.sender] = true;
    }

    function getNominees() public view returns (string[] memory) {
        return nominees;
    }

    function getResults() public view returns (uint256[] memory) {
        return voteCount;
    }
}

contract Membership {
    address public administrator;
    uint256 public subscriptionPrice = 0.01 ether;
    uint256 public subscriptionPeriod = 30 days;

    mapping(address => uint256) public activeUntil;

    constructor() {
        administrator = msg.sender;
    }

    function subscribe() public payable {
        require(msg.value == subscriptionPrice, "Incorrect subscription price");

        activeUntil[msg.sender] = block.timestamp + subscriptionPeriod;
    }

    function hasAccess(address user) public view returns (bool) {
        return activeUntil[user] > block.timestamp;
    }

    function updatePrice(uint256 newPrice) public {
        require(msg.sender == administrator, "Only administrator");
        subscriptionPrice = newPrice;
    }

    function withdrawFunds() public {
        require(msg.sender == administrator, "Only administrator");

        payable(administrator).transfer(address(this).balance);
    }
}

contract ProjectFunding {
    address public administrator;

    struct Project {
        string title;
        string details;
        uint256 requestedAmount;
        address payable creator;
        uint256 voteCount;
        bool funded;
    }

    Project[] public projectList;
    mapping(address => bool) public hasVoted;

    constructor() {
        administrator = msg.sender;
    }

    function proposeProject(
        string memory title,
        string memory details,
        uint256 requestedAmount
    ) public {
        projectList.push(Project({
            title: title,
            details: details,
            requestedAmount: requestedAmount,
            creator: payable(msg.sender),
            voteCount: 0,
            funded: false
        }));
    }

    function voteForProject(uint256 projectIndex) public {
        require(projectIndex < projectList.length, "Invalid project");
        require(!hasVoted[msg.sender], "Address has already voted");

        projectList[projectIndex].voteCount++;
        hasVoted[msg.sender] = true;
    }

    function depositFunds() public payable {
        require(msg.value > 0, "Deposit must be greater than zero");
    }

    function getProjects() public view returns (Project[] memory) {
        return projectList;
    }

    function contractBalance() public view returns (uint256) {
        return address(this).balance;
    }

    function distributeFunds() public {
        require(msg.sender == administrator, "Only administrator");

        uint256 totalVotes = 0;

        for (uint256 i = 0; i < projectList.length; i++) {
            totalVotes += projectList[i].voteCount;
        }

        require(totalVotes > 0, "There are no votes");

        uint256 availableFunds = address(this).balance;

        for (uint256 i = 0; i < projectList.length; i++) {
            Project storage project = projectList[i];

            if (project.voteCount > 0 && !project.funded) {
                uint256 amount = availableFunds * project.voteCount / totalVotes;

                if (amount > project.requestedAmount) {
                    amount = project.requestedAmount;
                }

                if (amount > 0) {
                    project.funded = true;
                    project.creator.transfer(amount);
                }
            }
        }
    }
}
