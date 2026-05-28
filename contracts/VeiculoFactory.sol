
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "./Veiculo.sol";
import "./MyAccessManager.sol";
import "@openzeppelin/contracts/utils/Strings.sol";


contract VeiculoFactory {

    MyAccessManager private accessManager;
    uint256 sinistrosCount;
    
    
    // guarda a referencia 
    mapping(uint256=> VeiculoContract) private veiculos;
    
    //Permitir comunicar off-chain o que aconteceu no contrato
    event veiculoRegistado(uint256 indexed id, address contrato);
    event sinistroCriado(address veiculo1, address veiculo2);

    constructor(address _accessManager) { 
        accessManager = MyAccessManager(_accessManager);
    }
  

    //função para registar o veiculo 
    function registarVeiculo(uint256 id, uint32 modeloID, uint32 marcaID, address addr) external
    {
        require( accessManager.hasRoleExternal(accessManager.REGISTO_ROLE(), msg.sender) , "utilizador Invalido"); 
        //converte a referencia do contrato para endereço normal e valida se ja existe
        require( address(veiculos[id]) == address(0) , "veiculo ja existe");

        require( modeloID != 0 && marcaID != 0, "Dados invalidos");

        VeiculoContract novoVeiculo = new VeiculoContract(
            id,
            modeloID,
            marcaID,
            addr,
            accessManager
        );
        
        veiculos[id] = novoVeiculo;
        emit veiculoRegistado(id, address(veiculos[id]));
    }


    //função responsavel por registar um sinistro
    function registarSinistro(uint256[] memory veiculosIds, uint256 dataSinistro, uint32 tipo, uint32 danos) external{
        
        require( accessManager.hasRoleExternal(accessManager.SEGURADORA_ROLE(), msg.sender) , "utilizador Invalido");   

        // Valida a veiculos
        for (uint256 i = 0; i < veiculosIds.length; i++) {
            VeiculoContract v = veiculos[veiculosIds[i]];
            require(address(v) != address(0), string(abi.encodePacked("Viatura invalida: ", Strings.toString(veiculosIds[i]))));
            v.addSinistro(dataSinistro, tipo, danos);
        }
                  
        sinistrosCount ++;

    } 

    function getVeiculo(uint256 veiculoId) external view returns (
        address veiculoaddress
        )
    {
        return (address(veiculos[veiculoId]));
    }
   
}
