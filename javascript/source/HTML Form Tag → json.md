## javascript

- JSON으로 변환

    ```javascript
    Object.fromEntries(new FormData(document.querySelector('#myForm')).entries())
    ```

- 임시로 POST 팝업창 띄우기

    ```javascript
    const rawData = "userId=&search="; // Payload Form Data 그대로 복붙

    const params = new URLSearchParams(rawData);

    // params.set('title', '수정할 내용'); 

    const form = document.createElement('form');
    form.action = 'http://localhost/server/test/requestApi.do';
    form.method = 'POST';

    const popupName = 'localPopup';
    window.open('', popupName, 'width=1000,height=800'); 
    form.target = popupName;

    for (const [key, value] of params.entries()) {
    const input = document.createElement('input');
    input.type = 'hidden';
    input.name = key;
    input.value = value;
    form.appendChild(input);
    }

    document.body.appendChild(form);
    form.submit();
    document.body.removeChild(form);
    ```