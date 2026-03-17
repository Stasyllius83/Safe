// SPDX-License-Identifier: UNLICENSED

pragma solidity 0.8.28;

import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {ERC1967Utils} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Utils.sol";

/// @title Контракт Proxy для обновления имплиментацией контракта HolderFlag
/// @author Станислав
/// @notice Внесены изменения для безопасности контракта
contract Proxy is ERC1967Proxy {
    error OnlyAdmin();
    error InsufficientBalance(uint256 balance, uint256 amount);
    error NotAcceptEtherDirectly();

    /**
     * @dev При деплое передаем адрес имплементации
     * Для имплементации использую контракт HolderFlagImplimentat
     */
    constructor(
        address implementation,
        bytes memory _data
    ) ERC1967Proxy(implementation, _data) {
        ERC1967Utils.changeAdmin(msg.sender);
    }

    /**
     * @dev Модификатор, который контролирует исполнение функции только от имени админа
     */
    modifier onlyAdmin() {
        address ca = ERC1967Utils.getAdmin();
        if (msg.sender != ca) {
            revert OnlyAdmin();
        }
        _;
    }

    /**
     * @notice Функция, для смены адреса админа
     * @param newAdmin адрес нового админа
     * @dev Меняет адрес админа
     */
    function changeAdmin(address newAdmin) external onlyAdmin {
        ERC1967Utils.changeAdmin(newAdmin);
    }

    /**
     * @notice Функция получения админа
     * @dev Получает адрес админа
     * @return admin Возвращает адрес админа
     */
    function getAdmin() external view returns (address admin) {
        return ERC1967Utils.getAdmin();
    }

    /**
     * @notice Функция получения имплементации
     * @dev Получает адрес имплиментации
     * @return impl Возвращает адрес имплиментации
     */
    function getImpl() external view returns (address impl) {
        return _implementation();
    }

    /**
     * @notice Функция установки новой имплементации
     * @param implementation адрес имплементации
     * @dev Выполняет обновление реализации
     */
    function setImpl(address implementation) external onlyAdmin {
        ERC1967Utils.upgradeToAndCall(implementation, "");
    }

    /**
     * @notice Функция receive
     * @dev Запрет на передачу ether
     */
    receive() external payable {
        revert NotAcceptEtherDirectly();
    }
}
