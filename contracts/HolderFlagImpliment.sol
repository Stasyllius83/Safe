// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import {ERC20Upgradeable} from "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import {AccessControlUpgradeable} from "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import {ERC20PermitUpgradeable} from "@openzeppelin/contracts-upgradeable/token/ERC20/extensions/ERC20PermitUpgradeable.sol";
import {ERC2771ContextUpgradeable} from "@openzeppelin/contracts-upgradeable/metatx/ERC2771ContextUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {ContextUpgradeable} from "@openzeppelin/contracts-upgradeable/utils/ContextUpgradeable.sol";

/**
 * @title Имплиментация контракта HolderFlag
 * @author Станислав
 * @notice Внесены изменения для безопасности контракта
 */
contract HolderFlagImpliment is
    Initializable,
    ContextUpgradeable,
    ERC20Upgradeable,
    ERC20PermitUpgradeable,
    ERC2771ContextUpgradeable(0x0000000000000000000000000000000000000000),
    AccessControlUpgradeable
{
    error InitializeOnlyByInitializer();

    /**
     * @notice Событие ChangeMinter
     * @param oldMinter адрес предыдущего минтера
     * @param newMinter адрес нового минтера
     * @dev Создается событие ChangeMinter при изменении минтера
     */
    event ChangeMinter(address indexed oldMinter, address indexed newMinter);

    /**
     * @notice Событие ChangeBurner
     * @param oldBurner адрес предыдущего бернера
     * @param newBurner адрес нового бернера
     * @dev Создается событие ChangeBurner при изменении бернера
     */
    event ChangeBurner(address indexed oldBurner, address indexed newBurner);

    /// @notice Разрешенный адрес для инициализации
    address public constant INITIALIZER_ADDRESS =
        0xf9dE824BD0E0b6bDfFA75B2e317Ee830d77dFC8f;

    /// @notice ADMIN_ROLE
    bytes32 public constant ADMIN_ROLE = keccak256("ADMIN_ROLE");
    /// @notice MINTER_ROLE
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    /// @notice BURNER_ROLE
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");

    /**
     * @notice Добавлена структура данных, которая будет развернута на выделенном пространстве
     */
    bytes32 private constant _ADDITIONAL_STORAGE_SLOT =
        0x4881443614f2808694476683de7e04cb858b07f694ef0a8994a657573f4deb00;

    /// @notice Добавлена структура данных, которая будет развернута на выделенном пространстве
    struct AddStorage {
        address currentMinter;
        address currentBurner;
        bytes32 DOMAIN_SEPARATOR;
        mapping(address account => uint256) nonces;
    }

    address private _trustedForwarder;

    modifier onlyInitializer() {
        if (msg.sender != INITIALIZER_ADDRESS) {
            revert InitializeOnlyByInitializer();
        }
        _;
    }

    /**
     * @dev Добавлена функция для получения данных из выделенного пространства в Storage
     */
    function _getAddStorage() private pure returns (AddStorage storage $) {
        assembly { $.slot := _ADDITIONAL_STORAGE_SLOT }
    }

    /**
     * @notice Добавлена функция получения нонса
     * @param account адрес аккаунта
     * @dev Для получения нонса аккаунта
     * @return nonce Возвращает нонс
     */
    function nonces(
        address account
    ) public view override(ERC20PermitUpgradeable) returns (uint256 nonce) {
        return _getAddStorage().nonces[account];
    }

    /**
     * @notice Инициализация контракта для настройки стора Proxy
     * @param trustedForwarder_ адрес доверенного релеера
     * @dev Инициализирует контракт
     */
    function initialize(
        address trustedForwarder_
    ) external initializer onlyInitializer {
        AddStorage storage $ = _getAddStorage();
        // Инициализация ERC20
        __ERC20_init("HolderFlag", "HF");
        // Инициализация Permit
        __ERC20Permit_init("HolderFlag");
        // Инициализация ERC2771 с указанием доверенного форвардера
        initializeErc2771Context(trustedForwarder_);
        // Инициализация AccessControl
        __AccessControl_init();
        $.currentBurner = address(0);
        $.currentMinter = address(0);
        address admin = msg.sender;
        _mint(admin, 1_000_000 ether);
        _grantRole(ADMIN_ROLE, admin);
        _setRoleAdmin(MINTER_ROLE, ADMIN_ROLE);
        _setRoleAdmin(BURNER_ROLE, ADMIN_ROLE);
    }

    /**
     * @dev Функция инициализации адресом доверенного форвардера
     */
    function initializeErc2771Context(
        address trustedForwarder_
    ) internal initializer {
        _trustedForwarder = trustedForwarder_;
    }

    /**
     * @notice Добавлена функция изменения минтера
     * @param minter адрес минтера
     * @dev Изменяет адрес минтера. Создает событие ChangeMinter
     */
    function changeMinter(address minter) external {
        AddStorage storage $ = _getAddStorage();
        address cm = $.currentMinter;
        if (cm != address(0)) {
            revokeRole(MINTER_ROLE, cm);
        }
        grantRole(MINTER_ROLE, minter);
        $.currentMinter = minter;
        emit ChangeMinter(cm, minter);
    }

    /**
     * @notice Добавлена функция изменения бернера
     * @param burner адрес бернера
     * @dev Изменяет адрес бернера. Создает событие changeBurner
     */
    function changeBurner(address burner) external {
        AddStorage storage $ = _getAddStorage();
        address cb = $.currentBurner;
        if (cb != address(0)) {
            revokeRole(BURNER_ROLE, cb);
        }
        grantRole(BURNER_ROLE, burner);
        $.currentBurner = burner;
        emit ChangeBurner(cb, burner);
    }

    /**
     * @dev Переопределение _msgSender для поддержки метатранзакций (ERC2771)
     */
    function _msgSender()
        internal
        view
        virtual
        override(ContextUpgradeable, ERC2771ContextUpgradeable)
        returns (address sender)
    {
        return super._msgSender();
    }

    /**
     * @dev Переопределение _msgData для поддержки метатранзакций (ERC2771)
     */
    function _msgData()
        internal
        view
        virtual
        override(ContextUpgradeable, ERC2771ContextUpgradeable)
        returns (bytes calldata)
    {
        return super._msgData();
    }

    /**
     * @dev Переопределение _contextSuffixLength для поддержки метатранзакций (ERC2771)
     */
    function _contextSuffixLength()
        internal
        view
        virtual
        override(ContextUpgradeable, ERC2771ContextUpgradeable)
        returns (uint256)
    {
        return super._contextSuffixLength();
    }
}
