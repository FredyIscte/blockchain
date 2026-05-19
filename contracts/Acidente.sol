
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;


contract SinistroContract {
    //Estrutura do Acidente
    struct Sinistro {
        uint256 dataSinistro;
        uint32 tipo;
        uint32 danos;
        address seguradora;
    }

    Sinistro private SinistroInfo;
    
    //Permitir comunicar off-chain o que aconteceu no contrato
    event SinstroRegis(uint256 indexed vid, uint256 km, address indexed utilizador);
    event roleAtribuido(bytes32 indexed role, address utilizador);

    constructor(uint256 _dataSinistro, uint32 _tipo, uint32 _danos, address _seguradora) {
        
            SinistroInfo = Sinistro({
                                        dataSinistro: _dataSinistro,
                                        tipo: _tipo,
                                        danos: _danos,
                                        seguradora: _seguradora
                                    });
    }
        

    //função para obter os dados de 1 Sinistro
    function getSinistro() external view returns (
        uint256 dataSinistro,
        uint32 tipo,
        uint32 danos,
        address seguradora
        )
    {
        return (
            SinistroInfo.dataSinistro,
            SinistroInfo.tipo,
            SinistroInfo.danos,
            SinistroInfo.seguradora
        );
    }
    
}
