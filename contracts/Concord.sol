// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

interface IERC20 {

    event Transfer(address indexed from, address indexed to, uint256 value);

    event Approval(address indexed owner, address indexed spender, uint256 value);

    function totalSupply() external view returns (uint256);

    function balanceOf(address account) external view returns (uint256);

    function transfer(address to, uint256 value) external returns (bool);

    function allowance(address owner, address spender) external view returns (uint256);

    function approve(address spender, uint256 value) external returns (bool);

    function transferFrom(address from, address to, uint256 value) external returns (bool);
}

interface IERC20Metadata is IERC20 {

    function name() external view returns (string memory);

    function symbol() external view returns (string memory);

    function decimals() external view returns (uint8);
}

abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }

    function _contextSuffixLength() internal view virtual returns (uint256) {
        return 0;
    }
}

interface IERC20Errors {
    error ERC20InsufficientBalance(address sender, uint256 balance, uint256 needed);
    error ERC20InvalidSender(address sender);
    error ERC20InvalidReceiver(address receiver);
    error ERC20InsufficientAllowance(address spender, uint256 allowance, uint256 needed);
    error ERC20InvalidApprover(address approver);
    error ERC20InvalidSpender(address spender);
}

abstract contract ERC20 is Context, IERC20, IERC20Metadata, IERC20Errors {
    mapping(address account => uint256) private _balances;

    mapping(address account => mapping(address spender => uint256)) private _allowances;

    uint256 private _totalSupply;

    string private _name;
    string private _symbol;

    constructor(string memory name_, string memory symbol_) {
        _name = name_;
        _symbol = symbol_;
    }

    function name() public view virtual returns (string memory) {
        return _name;
    }

    function symbol() public view virtual returns (string memory) {
        return _symbol;
    }

    function decimals() public view virtual returns (uint8) {
        return 18;
    }

    function totalSupply() public view virtual returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) public view virtual returns (uint256) {
        return _balances[account];
    }

    function transfer(address to, uint256 value) public virtual returns (bool) {
        address owner = _msgSender();
        _transfer(owner, to, value);
        return true;
    }

    function allowance(address owner, address spender) public view virtual returns (uint256) {
        return _allowances[owner][spender];
    }

    function approve(address spender, uint256 value) public virtual returns (bool) {
        address owner = _msgSender();
        _approve(owner, spender, value);
        return true;
    }

    function transferFrom(address from, address to, uint256 value) public virtual returns (bool) {
        address spender = _msgSender();
        _spendAllowance(from, spender, value);
        _transfer(from, to, value);
        return true;
    }

    function _transfer(address from, address to, uint256 value) internal {
        if (from == address(0)) {
            revert ERC20InvalidSender(address(0));
        }
        if (to == address(0)) {
            revert ERC20InvalidReceiver(address(0));
        }
        _update(from, to, value);
    }

    function _update(address from, address to, uint256 value) internal virtual {
        if (from == address(0)) {
            
            _totalSupply += value;
        } else {
            uint256 fromBalance = _balances[from];
            if (fromBalance < value) {
                revert ERC20InsufficientBalance(from, fromBalance, value);
            }
            unchecked {
               
                _balances[from] = fromBalance - value;
            }
        }

        if (to == address(0)) {
            unchecked {

                _totalSupply -= value;
            }
        } else {
            unchecked {

                _balances[to] += value;
            }
        }

        emit Transfer(from, to, value);
    }

    function _mint(address account, uint256 value) internal {
        if (account == address(0)) {
            revert ERC20InvalidReceiver(address(0));
        }
        _update(address(0), account, value);
    }

    function _burn(address account, uint256 value) internal {
        if (account == address(0)) {
            revert ERC20InvalidSender(address(0));
        }
        _update(account, address(0), value);
    }

    function _approve(address owner, address spender, uint256 value) internal {
        _approve(owner, spender, value, true);
    }

    function _approve(address owner, address spender, uint256 value, bool emitEvent) internal virtual {
        if (owner == address(0)) {
            revert ERC20InvalidApprover(address(0));
        }
        if (spender == address(0)) {
            revert ERC20InvalidSpender(address(0));
        }
        _allowances[owner][spender] = value;
        if (emitEvent) {
            emit Approval(owner, spender, value);
        }
    }

    function _spendAllowance(address owner, address spender, uint256 value) internal virtual {
        uint256 currentAllowance = allowance(owner, spender);
        if (currentAllowance < type(uint256).max) {
            if (currentAllowance < value) {
                revert ERC20InsufficientAllowance(spender, currentAllowance, value);
            }
            unchecked {
                _approve(owner, spender, currentAllowance - value, false);
            }
        }
    }
}

library SafeERC20 {

    error SafeERC20FailedOperation(address token);

    function safeTransfer(IERC20 token, address to, uint256 value) internal {
        _callOptionalReturn(token, abi.encodeCall(token.transfer, (to, value)));
    }

    function safeTransferFrom(IERC20 token, address from, address to, uint256 value) internal {
        _callOptionalReturn(token, abi.encodeCall(token.transferFrom, (from, to, value)));
    }

    function _callOptionalReturn(IERC20 token, bytes memory data) private {
        uint256 returnSize;
        uint256 returnValue;
        assembly ("memory-safe") {
            let success := call(gas(), token, 0, add(data, 0x20), mload(data), 0, 0x20)

            if iszero(success) {
                let ptr := mload(0x40)
                returndatacopy(ptr, 0, returndatasize())
                revert(ptr, returndatasize())
            }
            returnSize := returndatasize()
            returnValue := mload(0)
        }

        if (returnSize == 0 ? address(token).code.length == 0 : returnValue != 1) {
            revert SafeERC20FailedOperation(address(token));
        }
    }

}

abstract contract Ownable is Context {
    address private _owner;

    error OwnableUnauthorizedAccount(address account);

    error OwnableInvalidOwner(address owner);

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    constructor(address initialOwner) {
        if (initialOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _transferOwnership(initialOwner);
    }

    modifier onlyOwner() {
        _checkOwner();
        _;
    }

    function owner() public view virtual returns (address) {
        return _owner;
    }

    function _checkOwner() internal view virtual {
        if (owner() != _msgSender()) {
            revert OwnableUnauthorizedAccount(_msgSender());
        }
    }

    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(address(0));
    }

    function transferOwnership(address newOwner) public virtual onlyOwner {
        if (newOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _transferOwnership(newOwner);
    }

    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}

abstract contract Ownable2Step is Ownable {
    address private _pendingOwner;

    event OwnershipTransferStarted(address indexed previousOwner, address indexed newOwner);

    function pendingOwner() public view virtual returns (address) {
        return _pendingOwner;
    }

    function transferOwnership(address newOwner) public virtual override onlyOwner {
        _pendingOwner = newOwner;
        emit OwnershipTransferStarted(owner(), newOwner);
    }

    function _transferOwnership(address newOwner) internal virtual override {
        delete _pendingOwner;
        super._transferOwnership(newOwner);
    }

    function acceptOwnership() public virtual {
        address sender = _msgSender();
        if (pendingOwner() != sender) {
            revert OwnableUnauthorizedAccount(sender);
        }
        _transferOwnership(sender);
    }
}

abstract contract ReentrancyGuard {

    uint256 private constant NOT_ENTERED = 1;
    uint256 private constant ENTERED = 2;

    uint256 private _status;

    error ReentrancyGuardReentrantCall();

    constructor() {
        _status = NOT_ENTERED;
    }

    modifier nonReentrant() {
        _nonReentrantBefore();
        _;
        _nonReentrantAfter();
    }

    function _nonReentrantBefore() private {

        if (_status == ENTERED) {
            revert ReentrancyGuardReentrantCall();
        }

        _status = ENTERED;
    }

    function _nonReentrantAfter() private {

        _status = NOT_ENTERED;
    }

    function _reentrancyGuardEntered() internal view returns (bool) {
        return _status == ENTERED;
    }
}

library Panic {
    uint256 internal constant UNDER_OVERFLOW = 0x11;

    uint256 internal constant DIVISION_BY_ZERO = 0x12;
    function panic(uint256 code) internal pure {
        assembly ("memory-safe") {
            mstore(0x00, 0x4e487b71)
            mstore(0x20, code)
            revert(0x1c, 0x24)
        }
    }
}

library SafeCast {

    function toUint(bool b) internal pure returns (uint256 u) {
        assembly ("memory-safe") {
            u := iszero(iszero(b))
        }
    }
}

library Math {

    function mul512(uint256 a, uint256 b) internal pure returns (uint256 high, uint256 low) {

        assembly ("memory-safe") {
            let mm := mulmod(a, b, not(0))
            low := mul(a, b)
            high := sub(sub(mm, low), lt(mm, low))
        }
    }

    function ternary(bool condition, uint256 a, uint256 b) internal pure returns (uint256) {
        unchecked {

            return b ^ ((a ^ b) * SafeCast.toUint(condition));
        }
    }

    function mulDiv(uint256 x, uint256 y, uint256 denominator) internal pure returns (uint256 result) {
        unchecked {
            (uint256 high, uint256 low) = mul512(x, y);

            if (high == 0) {

                return low / denominator;
            }

            if (denominator <= high) {
                Panic.panic(ternary(denominator == 0, Panic.DIVISION_BY_ZERO, Panic.UNDER_OVERFLOW));
            }

            uint256 remainder;
            assembly ("memory-safe") {

                remainder := mulmod(x, y, denominator)

                high := sub(high, gt(remainder, low))
                low := sub(low, remainder)
            }

            uint256 twos = denominator & (0 - denominator);
            assembly ("memory-safe") {

                denominator := div(denominator, twos)

                low := div(low, twos)

                twos := add(div(sub(0, twos), twos), 1)
            }

            low |= high * twos;

            uint256 inverse = (3 * denominator) ^ 2;

            inverse *= 2 - denominator * inverse; 
            inverse *= 2 - denominator * inverse; 
            inverse *= 2 - denominator * inverse; 
            inverse *= 2 - denominator * inverse; 
            inverse *= 2 - denominator * inverse; 
            inverse *= 2 - denominator * inverse; 

            result = low * inverse;
            return result;
        }
    }

}

contract Concord is ERC20, Ownable2Step, ReentrancyGuard {
    using SafeERC20 for IERC20;
    enum Phase { CIRCULATION, WIND_DOWN, REDEMPTION, CLOSED }
    uint256 public constant PERIOD = 90 days;
    uint256 public constant TOKEN_UNIT = 1e6;
    IERC20 public immutable reserveToken;
    uint256 public immutable reserveUnit;
    uint8 public immutable reserveDecimals;
    uint256 public closingStartedAt;
    bool public closingStarted;

    error ZeroAmount();
    error InvalidReserve();
    error UnbackedSupply();
    error Unavailable();
    error AlreadyClosing();
    error UnsupportedReserveBehavior();
    error RenunciationDisabled();
    error InvalidNewOwner();
    error InvalidTokenAmount();

    event Bought(address indexed buyer, uint256 usdt, uint256 tokens, uint256 ownerTokens);
    event Sold(address indexed seller, uint256 tokens, uint256 usdt, uint256 ownerTokens);
    event VoluntaryBurn(address indexed holder, uint256 tokens);
    event ClosingStarted(uint256 start, uint256 redemptionStart, uint256 closedAt);
    event ReserveWithdrawn(address indexed recipient, uint256 usdt);

    constructor(address reserve_, address owner_) ERC20("Concord", "CNC") Ownable(owner_) {
        if (reserve_.code.length == 0 || reserve_ == address(this)) revert InvalidReserve();
        uint8 d = IERC20Metadata(reserve_).decimals();
        if (d != 6 && d != 18) revert InvalidReserve();
        reserveToken = IERC20(reserve_);
        reserveDecimals = d;
        reserveUnit = 10 ** uint256(d);
    }

    function decimals() public pure override returns (uint8) { return 6; }
    function bankBalance() public view returns (uint256) { return reserveToken.balanceOf(address(this)); }
 

    function phase() public view returns (Phase) {
        if (!closingStarted) return Phase.CIRCULATION;
        uint256 elapsed = block.timestamp - closingStartedAt;
        if (elapsed < PERIOD) return Phase.WIND_DOWN;
        if (elapsed < 2 * PERIOD) return Phase.REDEMPTION;
        return Phase.CLOSED;
    }

    function pricePerToken() external view returns (uint256 price, bool defined) {
        uint256 supply = totalSupply();
        return supply == 0 ? (0, false) : (Math.mulDiv(bankBalance(), TOKEN_UNIT, supply), true);
    }

    function _scaled(uint256 a, uint256 b, uint256 d, uint256 rate) internal pure returns (uint256) {
        uint256 q = Math.mulDiv(a, b, d);
        uint256 r = mulmod(a, b, d);
        uint256 base = Math.mulDiv(q, rate, 10_000);
        uint256 carry = (mulmod(q, rate, 10_000) + Math.mulDiv(r, rate, d)) / 10_000;
        return base + carry;
    }

    function previewBuy(uint256 amount) public view returns (uint256 userTokens) {
        (userTokens,) = _quoteBuy(amount);
    }

    function _quoteBuy(uint256 amount) private view returns (uint256 userTokens, uint256 ownerTokens) {
        if (phase() != Phase.CIRCULATION) revert Unavailable();
        if (amount == 0) revert ZeroAmount();
        uint256 supply = totalSupply();
        uint256 bank = bankBalance();
        if (supply == 0) {

            userTokens = _scaled(amount, 10_000 * TOKEN_UNIT, reserveUnit, 9750);
            ownerTokens = _scaled(amount, 10_000 * TOKEN_UNIT, reserveUnit, 50);
        } else {
            if (bank == 0) revert UnbackedSupply();
            userTokens = _scaled(amount, supply, bank, 9750);
            ownerTokens = _scaled(amount, supply, bank, 50);
        }
        if (userTokens == 0) revert ZeroAmount();
    }

    function previewSell(address seller, uint256 amount) public view returns (uint256 payout) {
        (payout,,) = _quoteSell(seller, amount);
    }

    function _quoteSell(address seller, uint256 amount)
        private view returns (uint256 payout, uint256 ownerTokens, uint256 burnTokens)
    {
        Phase p = phase();
        if (p == Phase.CLOSED) revert Unavailable();
        if (amount == 0) revert ZeroAmount();
        uint256 supply = totalSupply();
        if (amount > supply || amount > balanceOf(seller)) revert InvalidTokenAmount();
        uint256 bank = bankBalance();
        if (bank == 0) revert UnbackedSupply();
        bool free = p == Phase.REDEMPTION;
        bool ownerSale = seller == owner();
        payout = _scaled(amount, bank, supply, free ? 10_000 : ownerSale ? 9800 : 9750);
        ownerTokens = free || ownerSale ? 0 : Math.mulDiv(amount, 50, 10_000);
        burnTokens = amount - ownerTokens;
        if (payout == 0) revert ZeroAmount();
    }

    function buy(uint256 amount)
        external nonReentrant returns (uint256 userTokens)
    {
        uint256 fee;
        (userTokens, fee) = _quoteBuy(amount);
        uint256 beforeBank = bankBalance();
        reserveToken.safeTransferFrom(msg.sender, address(this), amount);
        if (bankBalance() != beforeBank + amount) revert UnsupportedReserveBehavior();
        _mint(msg.sender, userTokens);
        if (fee != 0) _mint(owner(), fee);
        emit Bought(msg.sender, amount, userTokens, fee);
    }

    function sell(uint256 amount)
        external nonReentrant returns (uint256 payout)
    {
        uint256 fee;
        uint256 burned;
        (payout, fee, burned) = _quoteSell(msg.sender, amount);
        if (fee != 0) _transfer(msg.sender, owner(), fee);
        _burn(msg.sender, burned);
        _payReserve(msg.sender, payout);
        emit Sold(msg.sender, amount, payout, fee);
    }

    function burn(uint256 amount) external nonReentrant {
        if (amount == 0) revert ZeroAmount();
        _burn(msg.sender, amount);
        emit VoluntaryBurn(msg.sender, amount);
    }

    function startClosing() external onlyOwner nonReentrant {
        if (closingStarted) revert AlreadyClosing();
        closingStarted = true;
        closingStartedAt = block.timestamp;
        emit ClosingStarted(block.timestamp, block.timestamp + PERIOD, block.timestamp + 2 * PERIOD);
    }

    function withdrawRemainingUsdt() external onlyOwner nonReentrant returns (uint256 amount) {
        if (phase() != Phase.CLOSED) revert Unavailable();
        amount = bankBalance();
        if (amount == 0) revert ZeroAmount();
        _payReserve(owner(), amount);
        emit ReserveWithdrawn(owner(), amount);
    }

    function _payReserve(address recipient, uint256 amount) private {
        uint256 beforeBank = bankBalance();
        uint256 beforeRecipient = reserveToken.balanceOf(recipient);
        reserveToken.safeTransfer(recipient, amount);
        if (bankBalance() != beforeBank - amount || reserveToken.balanceOf(recipient) != beforeRecipient + amount)
            revert UnsupportedReserveBehavior();
    }

    function transferOwnership(address nextOwner) public override onlyOwner nonReentrant {
        if (nextOwner == address(0) || nextOwner == address(this) || nextOwner == owner()) revert InvalidNewOwner();
        super.transferOwnership(nextOwner);
    }
    function acceptOwnership() public override nonReentrant { super.acceptOwnership(); }
    function cancelOwnershipTransfer() external onlyOwner nonReentrant { super.transferOwnership(address(0)); }
    function renounceOwnership() public override onlyOwner { revert RenunciationDisabled(); }
}
