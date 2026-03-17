# Задание 7. Проект по 7 модулю
## Цель:
1. Научиться осуществлять безопасность смарт-контрактов

## Описание/Пошаговая инструкция выполнения домашнего задания:
1. Возьмите один из своих предыдущих контрактов и выполните его самостоятельный аудит, попытайтесь найти и исправить ошибки, которые могут быть использованы для атак. Особое внимание уделите векторам атак, таким как reentrancy и тд. Также в дополнение проанализируйте и зафиксируйте в аудите возможность оптимизации газа.
2. Используйте анализаторы кода для Solidity, чтобы провести автоматическую проверку контракта на наличие проблем и нарушений best practices.
3. Учтите в своем контракте возможность его обновления и убедитесь, что обновление не приведет к critical issues.
4. Подготовьтесь к дополнительным вопросам на собеседовании по Solidity и разработке на блокчейнах.

## Что сделано
1. Для примера взяты контракты из [задания 4](https://github.com/Stasyllius83/blob/main/AccessMetaUpgrade):
    - [HolderFlagImpliment.sol](HolderFlagImpliment.sol).
    - [Proxy.sol](https://github.com/Stasyllius83/AccessMetaUpgrade/blob/main/contracts/Proxy.sol).

    Это имплементация контракта токена ERC20 и прокси, который использует ее.

2. Выполнен [аудит](./Audit.pdf) этих контрактов.

3. В соответствии с аудитом внесены изменения в контракты:
    - [HolderFlagImpliment.sol](./contracts/HolderFlagImpliment.sol).
    - [Proxy.sol](./contracts/Proxy.sol).
    Измения описаны в коде контракта комментариями.

4. Запуск линтера Solhint.
```shell
solhint 'contracts/**/*.sol'
```
5. Запуск анализатора безопасности Slither.
```shell
cd contracts
slither . --print human-summary
```
## Как запустить тест на локальной машине
Для запуска необходимо, чтобы на локальной машине было установлен программное обеспечение Node js.
1. Необходимо склонировать репозиторий:
```shell
git clone https://github.com/Stasyllius83/Safe.git
```
или
```shell
git clone git@github.com:Stasyllius83/Safe.git
```
2. Установить зависимости для Node js, например:
```shell
npm init
```
Для правильной работы необходимо:
1. Указать свой адреса в коде контракта [HolderFlagImpliment.sol](./contracts/HolderFlagImpliment.sol):
```solidity
contract HolderFlagImpliment is Initializable,
                                ContextUpgradeable,
                                ERC20Upgradeable,
                                ERC20PermitUpgradeable,
                                ERC2771ContextUpgradeable(0x0000000000000000000000000000000000000000),
                                AccessControlUpgradeable
    {
    error InitializeOnlyByInitializer();

    event ChangeMinter(address oldMinter, address newMinter);
    event ChangeBurner(address oldBurner, address newBurner);
    // Изменить данную константу!
    address public constant INITIALIZER_ADDRESS = 0xf9dE824BD0E0b6bDfFA75B2e317Ee830d77dFC8f;
```
2. Создать файл .env и записать в него приватный ключ для ранее добавленного адреса в следующей форме
```bash
SEPOLIA_PRIVATE_KEY=ВАШ_ПРИВАТНЫЙ_КЛЮЧ
```
